$input a_position
$output v_color0, v_texcoord01, v_shadowCoord

#include <bgfx_shader.sh>

uniform mat4 u_mCameraProj;
uniform mat4 u_mModel_Inst[40];

void main()
{
	vec4 worldPos = mul(u_mModel_Inst[0], vec4(a_position, 1.0));
	gl_Position = mul(u_mCameraProj, worldPos);
	v_shadowCoord = gl_Position;
	v_color0 = vec4_splat(1.0);
	v_texcoord01 = vec4_splat(0.0);
}
