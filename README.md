# nhatprx VS Code & Terminal Config (macOS)

Bộ cấu hình tùy chỉnh toàn diện cho **VS Code (`Code`)** và **Zsh Terminal** trên macOS theo phong cách **Anthropic / Claude**.

## Bao gồm những gì?
- **Giao diện & Màu sắc (`vscode/settings.json`)**:
  - Nền đen pha xám (`#161616` / `#111111`), accent cam đất signature của Claude (`#D97757` / `#C6613F`).
  - Bảng màu syntax tươi gọn, đồng bộ tooltip, suggest widget, menu, Problems icon (`△`, `i`, lỗi) và 16 màu ANSI Terminal.
  - Ẩn Copilot Chat UI nhưng vẫn bật gợi ý code inline (`editor.inlineSuggest.enabled`).
  - Header cửa sổ gọn chỉ hiển thị `Code`.
- **Phím tắt (`vscode/keybindings.json`)**:
  - `Cmd + O`: mở file/folder từ Finder (gỡ xung đột với IntelliJ Keybindings).
  - `` Cmd + ` ``: bật/tắt Terminal.
- **Font chữ (`fonts/`)**:
  - `Anthropic Mono Web` (+ Italic) cho Editor, Terminal và nội dung Markdown Preview (`fontSize: 12`).
  - Riêng Heading Markdown (`h1` – `h6`) dùng font có chân (`Anthropic Serif` / `New York`, `font-weight: 500`).
- **Logo & Tên app (`assets/watermark/`)**:
  - Thay logo watermark mặc định bằng biểu tượng trong suốt.
  - Đổi tên app & menu (`About Code` / `Quit Code`) thành `Code`.
- **Zsh Terminal (`zsh/`)**:
  - Bật màu `ls`, `grep` và Git prompt theo bảng màu Claude.
  - `Esc`: xóa nhanh toàn bộ dòng lệnh đang nhập.
  - Tự động khóa bàn phím về **English (`ABC`)** khi ở trong Terminal và tự khôi phục lại bộ gõ trước đó khi ra ngoài (`ime-ctrl`).

## Cách cài đặt (khi clone về máy mới)

```bash
git clone <repo-url> ~/vscode-config
cd ~/vscode-config
chmod +x install.sh
./install.sh
```

Nếu muốn cài luôn toàn bộ 76 extensions đã lưu trong `vscode/extensions.txt`:

```bash
./install.sh --with-extensions
```

Sau khi chạy xong:
1. Chạy `source ~/.zshrc` (hoặc mở tab Terminal mới).
2. Tắt hẳn `Code` (`Cmd + Q`) rồi mở lại.
