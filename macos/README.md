# macOS

需要 Python 3，并通过 launchd 以 root 身份运行。

```bash
sudo ./macos/install.sh
```

安装后会自动启动，并在每次开机时加载。查看状态和日志：

```bash
sudo launchctl print system/local.localsend-hosts-sync
tail -f /var/log/localsend-hosts-sync.log
```

设备映射会写入 `/etc/hosts`，格式为：

```text
192.168.1.10	localsend-123456789abc	# localsend-123456789abc
```

卸载：

```bash
sudo ./macos/uninstall.sh
```

卸载会保留日志文件。
