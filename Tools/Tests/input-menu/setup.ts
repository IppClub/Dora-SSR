import { Content, Path } from "Dora";

// Exercise the selected engine asset root even when an installed IDE owns the service.
Content.searchPaths = [Path(Content.assetPath, "Script", "Lib"), Path(Content.assetPath, "Script"), ...Content.searchPaths];
