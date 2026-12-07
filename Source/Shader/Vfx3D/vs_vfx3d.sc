$input a_position, a_texcoord0, a_color0
$output v_texcoord0, v_camDist, v_color0

#include <bgfx_shader.sh>

uniform mat4 u_vfxViewProj;
uniform highp vec4 u_vfxCamPos;

void main()
{
	gl_Position = mul(u_vfxViewProj, vec4(a_position, 1.0));
	v_texcoord0 = a_texcoord0;
	v_camDist = length(a_position - u_vfxCamPos.xyz);
	v_color0 = a_color0;
}
