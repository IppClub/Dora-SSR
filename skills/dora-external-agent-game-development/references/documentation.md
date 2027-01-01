# 查证 Dora 用法

先看用户提供的语言、平台、版本和报错。只在答案会因此改变时追问。项目内沿用已有语言，新手没指定时用 TypeScript。只读取用户指定的项目和与问题有关的资料。无需先安装 Dora。

## 按问题选来源

1. API 签名、回调和示例先看当前项目的声明（例如 `API/Dora.d.ts`），或查本机引擎的 `dora-api`。核对所属类型、参数、返回值和相邻注释。区分原生节点和 JSX 属性，区分 Lua 多返回值与 JS 语义。
2. 命令参数以本机子命令帮助为准。用 `Dora cli status --json` 了解本机版本和平台。安装、工作区和关联问题另看 [setup.md](setup.md)，不要为了答疑执行修复命令。
3. 编辑器操作和入门教学查对应平台的官方教程。CLI 支持时用 `dora-tutorial`，语言与用户一致。教程缺失、报错或无匹配时查[官方中文快速开始](https://dora-ssr.net/zh-Hans/docs/tutorial/quick-start/)及其导航里的相关章节。不要把移动端、桌面端和 Web IDE 的菜单混用。
4. 版本差异查[发行记录](https://github.com/IppClub/Dora-SSR/releases)，底层行为查[官方仓库](https://github.com/IppClub/Dora-SSR)对应版本的源码或示例。有仓库检出时也可查本地 `Docs`、`Assets/Script/Lib/Dora`。结合报错查[已知问题](https://github.com/IppClub/Dora-SSR/issues)，区分讨论、已合并改动和已发布功能。

## 先搜再读

下面是 TypeScript 查询示例。用搜索结果实际返回的路径和行号替换第二行的示例值。搜不到时改用类名、英文方法名或另一个语言区域，不要把资料缺失解释为功能不存在。

```sh
Dora cli doc search onTapped --source dora-api --lang ts -l zh-Hans -n 3
Dora cli doc read "@dora-doc/dora-api/Dora.d.ts" -l zh-Hans --start 3593 --end 3598
Dora cli doc search Sprite --source dora-tutorial --lang ts -l zh-Hans -n 3
```

## 怎么回答

对新手优先给一个可以独立运行的最小例子，写全导入、对象定义、必要的图片路径和运行位置。若只展示局部修改，标明它依赖的已有变量和插入位置。不要将一种写法说成必需条件，例如节点能否点击要核对实际命中区域，不能仅看是否显式设置了锚点。

先说用户眼下能做什么，再给必要的操作或最短示例。指出一个可观察的结果和失败时先查哪一项。用一句话标明实际查过的出处，例如版本、声明文件和符号，或能直接支持回答的官方页面。不要列未读的链接。若只能查到其他版本、无法联网或缺少关键事实，说明哪些结论还未核实，给出可执行的下一步。没有运行就不要声称已实测。
