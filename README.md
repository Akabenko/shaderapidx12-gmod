# shaderapidx12
<div>
  <a href="https://discord.gg/gshaders" target="_blank" rel="noopener noreferrer"><img src="https://img.shields.io/discord/678074864346857482?label=discord&logo=Discord&logoColor=%23FFFFFF" alt="Discord" /></a>
</div>

Custom module that allow to runs Garry's mod x64 on DirectX 12 with 11_0 features. Shader model 6.4 used for broad GPUs support. Implementation based on DirectX 12 of [WickedEngine](https://github.com/turanszkij/wickedengine). Shaders based on [Source SDK 2013](https://github.com/ValveSoftware/source-sdk-2013/tree/master), [LUX](https://github.com/LUX-Shaders-Team/LUX-Shaders) and [s&box](https://github.com/Facepunch/sbox-public).
# Usage
## Installation guide
1. Download [last release](https://github.com/Akabenko/shaderapidx12-gmod/releases).
2. Extract achive to `steamapps\common\GarrysMod` folder.
3. Open GMod properties, select either **Default Public** or **dev** version in "Game Versions & Betas"
4. Add lauch command line: `-shaderapi shaderapidx12`
<br>**x86-64 version causes "Missing shader API" error. Switch to Default  Public/dev version of the game**
## Technical support
[Discord of GShaders](https://discord.gg/gshaders), use `#shaderapidx12-update` threads with discussion.
## Linux usage
Use Proton instead of the native Linux build, for DX12 add this to the launch options: 
```cpp
WINEDLLOVERRIDES="wsock32=n,b" %command% -shaderapi shaderapidx12
```
`wsock32.dll` runs runtime hex patch to add `-shaderapi` launch param for `launcher.dll`. Prev shaderapis like shaderapidx11 replaced the `launcher.dll`, and every Gmod update undo this file. So we use runtime patch of launcher. [Add -shaderapi (-shaderdll) param for launcher.dll #3253](https://github.com/Facepunch/garrysmod-requests/issues/3253) Closed as not planned.
## VKD3D DXVK
For Vulkan wrapper usage, use:
1. Download last release of [VKD3D](https://github.com/HansKristian-Work/vkd3d-proton).
2. Install `d3d12core.dll` to `steamapps\common\GarrysMod\`.
3. Install `d3d12.dll` to `steamapps\common\GarrysMod\bin\`**win64**.
4. Download last release of [DXVK](https://github.com/doitsujin/dxvk/releases).
5. Install `dxgi.dll` to `steamapps\common\GarrysMod\bin\`**win64**.
<br>Game will not start without `dxgi.dll` from DXVK. See [Using vkd3d-proton](https://github.com/HansKristian-Work/vkd3d-proton#using-vkd3d-proton). You can place `d3d12core.dll` to `steamapps\common\GarrysMod\win64`, but then `System32\D3D12Core.dll` can override the `d3d12core.dll`, so use `steamapps\common\GarrysMod\` folder for `d3d12core.dll` file.
### RenderDoc Linux VKD3D
Use launch params:
```cpp
ENABLE_VULKAN_RENDERDOC_CAPTURE=1 WINEDLLOVERRIDES="wsock32=n,b" %command% -shaderapi shaderapidx12
```
## HLMV usage
HLMV and HLMV++ supports `-shaderapi` launch param by default. Its allow to launch HLMV on DX12 by the same way as Gmod.
## Not supported:
**Hammer** (dont has `-shaderapi`), **Hammer++** (not ported to main branch), **Reshade** (soon), **DXVK** (not created for DX12, use VK3D). `dxgi.dll` from DXVK without `d3d12.dll` from VK3D3 will cause the crash. `dxgi.dll` from ReShade without `d3d12.dll` cause the crash. 
# Features
[Full list of features](features.txt)<br/>
- **VTF version v7.6**
<br>Use [VTFEdit++](https://github.com/ficool2/VTFLib/tree/master) or [MareTF](https://github.com/craftablescience/MareTF/tree/mane) to create textures. MareTF also allow to create Titanfall BC7 BC6H as 7.5. Supported all ficool2's formats.
- **[Parallax corrected cubemaps](https://github.com/Akabenko/shaderapidx12-gmod/wiki#parallax-corrected-cubemaps)**
<br>Use [VBSP++](https://ficool2.github.io/HammerPlusPlus-Website/tools.html).
- **[PBR](https://developer.valvesoftware.com/wiki/PBR_(Strata_shader)) shader**
<br>Introduces a new PBR shader that attempts to create realistic reactions to light, including MRAO (Metal-Roughness Ambient Occlusion). Ported from [Alien Swarm: Reactive Drop](https://github.com/ReactiveDrop/reactivedrop_public_src/commit/6fded2eb012b5f832e8cb5226c2e781d387cec08) with Strata Source additions with reversed features from Momentium mode with [Preintegrated Subsurface Scattering](https://www.slideshare.net/slideshow/penner-preintegrated-skin-rendering-siggraph-2011-advances-in-realtime-rendering-course/13966747), implementation from [WhiteRedDragons sfm_pbr_additions](https://github.com/WhiteRedDragons/sfm_pbr_additions).
<br>[Parallax Occlusion Mapping](https://developer.valvesoftware.com/wiki/Parallax_mapping) to add pseudo-3D illusion of depth into textures, adding more realism and detail without ballooning polygon count.
- **G-Buffer**
- **Cascade Shadow Mapping**
With OptimizedPCF 3x3 filtering from [MJP Shadows](https://github.com/TheRealMJP/Shadows).
<br>Use [VRAD++](https://ficool2.github.io/HammerPlusPlus-Website/tools.html). [env_cascade_light](https://developer.valvesoftware.com/wiki/Env_cascade_light) provides dynamic, high-resolution cascade shadow mapping for the outdoor light of [light_environment](https://developer.valvesoftware.com/wiki/Light_environment).
- **[Bicubic](https://en.wikipedia.org/wiki/Bicubic) lightmap filtering**

## System requirements

|| Minimum | Recommended |
|--| ------------- | ------------- |
|Operating system (OS)| Windows 10 or Linux with Proton, using [VKD3D](https://github.com/Akabenko/shaderapidx12-gmod#vkd3d-dxvk) | Windows 10 22H2 or Windows 11 |
|Video card (GPU)| Direct3D 12 capable with 11_0 features<br>AMD RX Vega 7 iGPU<br>or equivalent with support for Shader Model 6.4 | Direct3D 12 capable<br>AMD Radeon RX 580 |

## Creating own shaders
You can compile shader model 6.X shaders for [Screenspace_General](https://developer.valvesoftware.com/wiki/Screenspace_General), using [SCell555 dxc ShaderCompile](https://github.com/SCell555/ShaderCompile/releases/tag/build_235_20231013.2).

## Credits
Thanks you:
- Turánszki János — for the [WickedEngine](https://github.com/turanszkij/wickedengine).
- Sam  — shader code of [s&box](https://github.com/Facepunch/sbox-public).
- ShiroDkxtro2 — [LUX Shaders](https://github.com/LUX-Shaders-Team/LUX-Shaders).
- YuRaNnNzZZ — adding of `-shaderapi` param.
- LVutner — creating of Encoding code for Velocity.

