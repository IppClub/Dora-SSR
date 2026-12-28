import {useCallback} from 'react';
import useDocusaurusContext from '@docusaurus/useDocusaurusContext';
import {useBaseUrlUtils as useOriginalBaseUrlUtils} from '@original/useBaseUrl';

export {default, addBaseUrl} from '@original/useBaseUrl';

// The blog theme requests absolute URLs for social tags and JSON-LD.
// Shared image paths already include the deployment base, without a locale.
export function useBaseUrlUtils() {
	const {siteConfig: {url, customFields: {sharedImagesBaseUrl}}} = useDocusaurusContext();
	const {withBaseUrl} = useOriginalBaseUrlUtils();
	return {
		withBaseUrl: useCallback((path, options) => {
			if (options?.absolute && path?.startsWith(sharedImagesBaseUrl)) return url + path;
			return withBaseUrl(path, options);
		}, [url, sharedImagesBaseUrl, withBaseUrl]),
	};
}
