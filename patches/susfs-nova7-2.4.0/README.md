# SuSFS v2.4.0 + SukiSU nova7 集成

## 上游

| 项 | 值 |
|---|---|
| 地址 | https://git.zako.shirkneko.top:20004/shirkneko/SukiSU |
| HEAD | `2fdbb65`（2026-12-12） |
| 提交数 | 4193 |
| KSU_VERSION | 35189 |
| KERNEL_SU_UAPI_VERSION | **7**（旧上游为 6） |

> 旧上游 GitHub 已停滞（`1439545f`，4008 提交，11-17），项目迁移到自建 Gitea。

## 补丁

`nova7-changes.patch` —— 相对上游 HEAD 的完整改动（18 个文件）。

## 三处必须保留的符号冲突修复

1. **`ksu_su_compat_enabled`** —— 上游仍定义为 `bool`（1 字节），而 2.4.0 内核按 `struct static_key_true`（16 字节）访问，`static_branch_unlikely` 会读到垃圾 `jump_entry` 指针导致野指针 panic。修复：上游变量改名 `ksu_su_compat_flag`，兼容层用 `DEFINE_STATIC_KEY_TRUE` 提供真正的 static key。
2. **`ksu_handle_execveat_sucompat`** —— 内核 `fs/exec.c` 声明 5 参，上游定义 3 参，内核把 `&flags`（int）当 `pt_regs *` 传入。修复：上游改名 `ksu_syshook_execveat_sucompat`，兼容层提供 5 参 no-op。
3. **`ksu_handle_setresuid`** —— 内核 3 参，上游 2 参。修复：改名 `ksu_syshook_setresuid`。

另外 `ksu_stop_input_hook_runtime()` 里加了 `static_branch_disable(&ksu_is_input_hook_enabled)`，否则 2.4.0 内核内建的 input 钩子在开机后仍会统计音量下键，累计 3 次误触发安全模式。

## 验证

| 检查项 | 结果 |
|---|---|
| 编译 | `MAKE_EXIT=0`，0 错误 |
| `ksu_su_compat_enabled` | 16 字节（正确 static key） |
| `ksu_handle_vfs_fstat` | 128 字节（真实实现） |
| `ksu_stop_input_hook_runtime` | 88 字节（含 disable） |
| 实机 | 开机 / root / ksud uapi:7 / susfs extension AVAILABLE / KPM AVAILABLE / LSPosed 正常 |
