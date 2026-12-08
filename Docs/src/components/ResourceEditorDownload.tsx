import React, {type ReactNode} from 'react';
import useBaseUrl from '@docusaurus/useBaseUrl';
import useDocusaurusContext from '@docusaurus/useDocusaurusContext';

export default function ResourceEditorDownload({children}: {children: ReactNode}) {
  const {siteConfig} = useDocusaurusContext();
  const filename = 'resource-editors-demo.zip';
  const suffix = process.env.NODE_ENV === 'production' ? siteConfig.customFields?.archiveSuffix ?? '' : '';
  const url = useBaseUrl(`/files/${filename}${suffix}`);
  return <a href={url} download={filename}>{children}</a>;
}
