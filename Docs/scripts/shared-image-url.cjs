// Run after Docusaurus's image loaders, including its inline Markdown loader.
// Give emitted images the same URL in the server HTML and client bundles.
module.exports = function sharedImageUrl(source) {
	const {baseUrl} = this.getOptions();
	return source.replace(/__webpack_public_path__\s*\+\s*("assets\/images\/(?:[^"\\]|\\.)+")/g,
		(_expression, path) => JSON.stringify(baseUrl + JSON.parse(path)));
};
