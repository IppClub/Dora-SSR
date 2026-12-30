// @preview-file on clear
import { App, Node } from "Dora";
import { ResourceDownloader } from "Script/Tools/ResourceDownloader/View";

const node = Node();
const catalog = new ResourceDownloader(node);
node.schedule(() => {
	const { width, height } = App.visualSize;
	catalog.update(0, 0, width, height);
	return false;
});
