#! /usr/bin/env node

/* eslint no-console: 0 */

/**
 * Print a Markdown summary of a Clover coverage report: the total and one row per file.
 *
 *   node .github/scripts/coverage-summary.js tests/_output/php-coverage.xml >> "$GITHUB_STEP_SUMMARY"
 *
 * The numbers come from the <metrics> element PHPUnit writes for every file, so the total matches
 * the "Lines:" figure in PHPUnit's own text summary. Under wp-env the report holds container paths
 * (/var/www/html/wp-content/plugins/<slug>/inc/Foo.php); each one is shortened to the part that
 * exists in the checkout (inc/Foo.php).
 *
 * Exits 1 when the report is missing or lists no files, so a coverage run that silently stopped
 * measuring fails instead of printing an empty table.
 */

const fs = require( 'fs' );
const path = require( 'path' );

const XML_ENTITIES = {
	'&amp;': '&',
	'&lt;': '<',
	'&gt;': '>',
	'&quot;': '"',
	'&apos;': "'",
};

/**
 * Read one attribute from the attribute source of an XML tag.
 *
 * @param {string} source Attributes, e.g. ` name="inc/Foo.php" statements="4"`.
 * @param {string} name   Attribute name.
 * @return {string} The decoded value, or '' when the attribute is absent.
 */
function attribute( source, name ) {
	const match = new RegExp( `\\s${ name }="([^"]*)"` ).exec( source );
	return match
		? match[ 1 ].replace(
				/&(amp|lt|gt|quot|apos);/g,
				( entity ) => XML_ENTITIES[ entity ]
			)
		: '';
}

/**
 * Shorten a report path to the longest trailing part that exists in the working directory.
 *
 * @param {string} reportPath Path as written in the report.
 * @return {string} Repository-relative path, or the report path when no part of it exists here.
 */
function repoPath( reportPath ) {
	const parts = reportPath.split( /[\\/]/ ).filter( Boolean );
	for ( let i = 0; i < parts.length; i++ ) {
		const candidate = parts.slice( i ).join( '/' );
		if ( fs.existsSync( candidate ) ) {
			return candidate;
		}
	}
	return reportPath;
}

/**
 * Format a share as a percentage with two decimals, rounded the way PHPUnit's text report does.
 *
 * @param {number} covered
 * @param {number} total
 * @return {string} e.g. '99.17%', or 'n/a' when there is nothing to measure.
 */
function percent( covered, total ) {
	return total === 0
		? 'n/a'
		: `${ ( ( covered / total ) * 100 ).toFixed( 2 ) }%`;
}

/**
 * Make a path safe for a Markdown table cell.
 *
 * @param {string} text
 * @return {string} Text without control characters, HTML or unescaped pipes.
 */
function cell( text ) {
	return text
		.replace( /\p{Cc}/gu, '' )
		.replace( /&/g, '&amp;' )
		.replace( /</g, '&lt;' )
		.replace( />/g, '&gt;' )
		.replace( /\|/g, '\\|' );
}

/**
 * Parse the per-file metrics out of a Clover report.
 *
 * A <file> can sit under <project> or under a <package>. Its own <metrics> is the last one inside
 * it; the ones before belong to its classes.
 *
 * @param {string} xml Report contents.
 * @return {Array<Object>} One entry per file: path, lines, coveredLines, methods, coveredMethods.
 */
function parseClover( xml ) {
	const files = [];
	for ( const [ , fileAttributes, body ] of xml.matchAll(
		/<file(\s[^>]*)>([\s\S]*?)<\/file>/g
	) ) {
		const metrics = [ ...body.matchAll( /<metrics(\s[^>]*)\/>/g ) ].pop();
		if ( ! metrics ) {
			continue;
		}
		const value = ( name ) => Number( attribute( metrics[ 1 ], name ) );
		files.push( {
			path: repoPath( attribute( fileAttributes, 'name' ) ),
			lines: value( 'statements' ),
			coveredLines: value( 'coveredstatements' ),
			methods: value( 'methods' ),
			coveredMethods: value( 'coveredmethods' ),
		} );
	}
	return files;
}

/**
 * Build the Markdown summary.
 *
 * @param {Array<Object>} files parseClover() result.
 * @param {string}        title Heading text.
 * @return {string} Markdown.
 */
function formatSummary( files, title ) {
	const sum = ( key ) =>
		files.reduce( ( total, file ) => total + file[ key ], 0 );
	const lines = sum( 'lines' );
	const coveredLines = sum( 'coveredLines' );
	const methods = sum( 'methods' );
	const coveredMethods = sum( 'coveredMethods' );

	// Interfaces and other files without executable lines have nothing to show. The rest go least
	// covered first, so the gaps are at the top of the table.
	const measured = files.filter( ( file ) => file.lines > 0 );
	const rows = measured
		.sort(
			( a, b ) =>
				a.coveredLines / a.lines - b.coveredLines / b.lines ||
				a.path.localeCompare( b.path )
		)
		.map(
			( file ) =>
				`| \`${ cell( file.path ) }\` | ${ file.coveredLines } / ${
					file.lines
				} | ${ percent( file.coveredLines, file.lines ) } | ${
					file.coveredMethods
				} / ${ file.methods } |`
		);

	return [
		`### ${ title }`,
		'',
		`Lines: **${ percent( coveredLines, lines ) }** (${ coveredLines } of ${ lines }). ` +
			`Methods: ${ percent( coveredMethods, methods ) } (${ coveredMethods } of ${ methods }). ` +
			`Files: ${ measured.length } with executable lines, ${
				files.length - measured.length
			} without.`,
		'',
		'<details>',
		'<summary>Coverage per file, least covered first</summary>',
		'',
		'| File | Lines covered | Lines % | Methods covered |',
		'| --- | ---: | ---: | ---: |',
		...rows,
		'',
		'</details>',
		'',
	].join( '\n' );
}

function main() {
	const [ report, title = 'PHP coverage' ] = process.argv.slice( 2 );
	if ( ! report ) {
		console.error( 'Usage: coverage-summary.js <clover.xml> [title]' );
		return 2;
	}

	let xml;
	try {
		xml = fs.readFileSync( report, 'utf8' );
	} catch ( error ) {
		console.error(
			`coverage-summary: cannot read ${ path.resolve( report ) } (${
				error.code || error.message
			}). Did PHPUnit run with a coverage driver?`
		);
		return 1;
	}

	const files = parseClover( xml );
	if ( files.length === 0 ) {
		console.error(
			`coverage-summary: ${ report } lists no files. Is Xdebug on (wp-env start --xdebug=coverage)?`
		);
		return 1;
	}

	process.stdout.write( formatSummary( files, title ) );
	return 0;
}

process.exitCode = main();
