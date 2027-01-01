// 在空项目中保存为 init.ts。点击按钮计数，进度条每两秒循环一次。
import { App, Color, Color3, Director, DrawNode, Label, Node, Rect, Size, Vec2 } from "Dora";

const button: Node.Type = Node();
button.size = Size(260, 80);
button.anchor = Vec2(0.5, 0.5);
button.addTo(Director.ui);

const panel: DrawNode.Type = DrawNode();
panel.drawRoundedRect(Rect(0, 0, 260, 80), 14, Color(Color3(0x145448), 255));
panel.addTo(button);

const bar = DrawNode();
bar.drawRoundedRect(Rect(0, 0, 220, 4), 2, Color(Color3(0x92efd1), 255));
bar.position = Vec2(20, 12);
bar.addTo(button);

const label: Label.Type = Label("sarasa-mono-sc-regular", 26, true)!;
label.anchor = Vec2(0.5, 0.5);
label.position = Vec2(130, 45);
label.text = "点击计数";
label.addTo(button);

let count = 0;
button.onTapped(() => {
    count++;
    label.text = `已点击 ${count} 次`;
});

let elapsed = 0;
button.schedule(dt => {
    elapsed = (elapsed + dt) % 2;
    bar.scaleX = elapsed / 2;
    const scale = Math.min(1, App.bufferSize.width / 300, App.bufferSize.height / 120);
    button.scaleX = button.scaleY = scale;
    return false;
});
