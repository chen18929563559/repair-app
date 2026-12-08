# -*- coding: utf-8 -*-
"""
二维码生成 + 局域网下载服务器
用途：把打包好的 APK 放到一个网址，手机微信/浏览器扫码即可下载安装。

用法：
  1) 先安装依赖：pip install qrcode[pil]
  2) 把 APK 放到项目 build/app/outputs/flutter-apk/app-release.apk
  3) 运行：python tools/make_qr.py
  4) 脚本会自动获取本机局域网 IP，生成二维码图片 qrcode.png，并启动下载服务器
  5) 手机和电脑连同一个 WiFi，用微信/浏览器扫 qrcode.png 即可下载
"""
import os
import socket
import subprocess
import sys
import threading
import http.server
import socketserver
import functools

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
APK_PATH = os.path.join(PROJECT_DIR, "build", "app", "outputs", "flutter-apk", "app-release.apk")
PORT = 8000


def get_lan_ip():
    """获取本机局域网 IP"""
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("8.8.8.8", 80))
        ip = s.getsockname()[0]
        s.close()
        return ip
    except Exception:
        return "127.0.0.1"


def make_qr(url, out_path):
    """生成二维码图片"""
    try:
        import qrcode
    except ImportError:
        print("未安装 qrcode，正在自动安装...")
        subprocess.check_call([sys.executable, "-m", "pip", "install", "qrcode[pil]"])
        import qrcode

    qr = qrcode.QRCode(version=1, box_size=10, border=2,
                       error_correction=qrcode.constants.ERROR_CORRECT_M)
    qr.add_data(url)
    qr.make(fit=True)
    img = qr.make_image(fill_color="black", back_color="white")
    img.save(out_path)
    print(f"二维码已生成：{out_path}")


def start_server():
    """启动文件下载服务器（只服务 APK 所在目录）"""
    directory = os.path.dirname(APK_PATH)
    handler = functools.partial(http.server.SimpleHTTPRequestHandler, directory=directory)
    # 允许端口复用
    socketserver.TCPServer.allow_reuse_address = True
    with socketserver.TCPServer(("0.0.0.0", PORT), handler) as httpd:
        print(f"下载服务器已启动，端口 {PORT}，按 Ctrl+C 停止")
        httpd.serve_forever()


def main():
    if not os.path.exists(APK_PATH):
        print(f"未找到 APK：{APK_PATH}")
        print("请先按《打包与扫码下载指南.md》打出 app-release.apk")
        return

    ip = get_lan_ip()
    url = f"http://{ip}:{PORT}/app-release.apk"
    print(f"本机局域网 IP：{ip}")
    print(f"下载链接：{url}")

    qr_path = os.path.join(PROJECT_DIR, "qrcode.png")
    make_qr(url, qr_path)

    print("\n请用手机（与电脑同一 WiFi）扫描项目根目录的 qrcode.png 下载安装。")
    print("提示：部分手机浏览器下载 apk 会提示风险，选择「继续下载/允许安装未知来源」即可。\n")

    t = threading.Thread(target=start_server, daemon=True)
    t.start()
    try:
        t.join()
    except KeyboardInterrupt:
        print("\n已停止服务器")


if __name__ == "__main__":
    main()
