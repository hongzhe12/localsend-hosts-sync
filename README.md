# LocalSend Hosts Sync

监听 LocalSend 的 UDP 组播 `224.0.0.167:53317`，把发现的设备写入 Windows hosts 文件。

## 系统要求

- Windows 10/11 x64
- 不需要安装 Python
- 安装、卸载需要管理员权限

## 安装

双击 `install.cmd`，确认管理员权限提示。安装脚本会：

1. 安装并启动 Windows 服务；
2. 设置开机自动启动；
3. 添加 UDP 53317 入站防火墙规则。

服务以 `LocalSystem` 身份运行，具备修改 hosts 的权限。

## 使用

设备映射会追加到：

```text
C:\Windows\System32\drivers\etc\hosts
```

设备首次出现或 IP 变化时才会写入，重复广播不会重复更新。

日志目录：`logs`。查看日志：

```powershell
Get-Content .\logs\localsend-hosts-sync.out.log -Encoding oem -Tail 50
```

## 卸载

双击 `uninstall.cmd`。它只卸载服务和防火墙规则，不删除安装目录、源码或日志。

## 文件说明

- `app\localsend-hosts-sync-core.exe`：Nuitka 编译后的程序
- `localsend-hosts-sync.exe`：WinSW 服务包装器
- `localsend-hosts-sync.xml`：WinSW 服务配置
- `source\localsend-hosts-sync.py`：完整 Python 源码
- `install.cmd` / `uninstall.cmd`：安装与卸载入口
