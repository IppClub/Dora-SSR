import {getGodotProjectTemplate as template, type GodotProjectType} from '../../../Assets/Script/Dev/ProjectTemplates';
export {isGodotProjectType} from '../../../Assets/Script/Dev/ProjectTemplates';
export type {GodotProjectType, ProjectTemplateFile} from '../../../Assets/Script/Dev/ProjectTemplates';

export function getGodotProjectTemplate(type: GodotProjectType, name: string) {
	return template(type, JSON.stringify(name));
}
