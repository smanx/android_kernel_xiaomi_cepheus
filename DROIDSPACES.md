# cepheus 4.14 kernel with Droidspaces + KernelSU-Next

给小米 9（cepheus）在 crDroid 12 / Android 16 上使用的自编译内核配置与 GitHub Actions 工作流。

## 文件说明

| 文件 | 放到 fork 的位置 |
|---|---|
| `droidspaces.config` | 内核根目录 |
| `.github/workflows/build-kernel.yml` | 内核 `.github/workflows/` |

上游内核仓库：https://github.com/crdroidandroid/android_kernel_xiaomi_cepheus （分支 `16.0`）

## 部署步骤

1. 打开 https://github.com/crdroidandroid/android_kernel_xiaomi_cepheus ，点右上角 **Fork**（fork 到自己账号下）。
2. 在 fork 里切换到 **`16.0`** 分支。
3. 把本目录的 `droidspaces.config` 上传到内核根目录，把 `build-kernel.yml` 上传到 `.github/workflows/`。
4. 确认仓库 **Settings → Actions → General → Workflow permissions** 为 `Read and write permissions`（Release 需要写权限）。
5. 进入 **Actions** 标签，选中 `Build cepheus kernel (Droidspaces + KernelSU-Next)`，点 **Run workflow**。也可以直接 push 修改 `droidspaces.config` 来触发。
6. 构建完成后在 **Releases** 里下载 `Droidspaces-cepheus-4.14-KSU-Next.zip` 和 `SHA256SUMS.txt`。

> 工具链：AOSP `clang-r416183b1`（commit `1c1069109f294e9ffbdc1ff8541394ab4b5d941d`），与上游 `build.sh` 一致；CI 会自动下载并缓存。
> 产物同时作为 Actions artifact 上传，方便 Release 出问题时取回。

## 刷入步骤

1. **备份当前 boot**。OFOX recovery → Backup → Boot；或从当前 crDroid 包里提取原 `boot.img` 保存好。
2. 手机进 OFOX recovery（crDroid 页面提供的 recovery 即可）。
3. Install → 选择 `Droidspaces-cepheus-4.14-KSU-Next.zip` → 滑动刷入。
4. **不要 wipe**，不要刷 vendor/firmware。RETROFIT 机型只动 boot 分区。
5. 重启系统。
6. 打开 KernelSU 管理器确认 root 已生效。
7. 安装 Droidspaces APK → Settings → Requirements → **Check Requirements**，`[MUST HAVE]` / `[RECOMMENDED]` 应全绿。
8. 命令行复核：`adb shell su -c 'uname -r; droidspaces check'`

## 发行版选择（4.14 内核）

- 稳定选择：Debian 12、Ubuntu 24.04、Fedora 41 及更早（systemd ≤ 257），**不需要额外内核补丁**。
- systemd 258+ 需要 https://github.com/Droidspaces/droidspaces-backports 的 `kernel-4.14-series` 补丁；第一版先不要加，避免排查困难。

## 出问题怎么办

- **卡开机 / bootloop**：进 OFOX 恢复第 1 步备份的 boot，或刷回 crDroid 包里的原 `boot.img`。
- **Check Requirements 有红项**：把截图发到 Droidspaces Telegram 讨论组；确认刷的 zip 是最新 Release。
- **编译失败**：
  - 若是 clang 下载失败，手动检查 workflow 里的 `CLANG_COMMIT` 是否仍可从 android.googlesource.com 下载。
  - 若是 `merge_config.sh` 报缺失选项，说明上游 defconfig 变动，对照 Droidspaces 文档更新 `droidspaces.config`。
  - 若 CI 跑到超时，可在 workflow 里把 `runs-on` 换成更大的 runner 或减少 `droidspaces.config` 里的可选网络选项。
- **`CONFIG_ANDROID_PARANOID_NETWORK=n` 导致某些应用异常**：这是 Droidspaces 文档对老内核的建议；如确实冲突，可改回 `=y`，但容器网络可能不正常。

## 说明

- 内核已包含 KernelSU-Next 与 SUSFS 子模块，没有额外刷 Magisk/KSU 模块。
- 官方 Droidspaces 文档里的 non-GKI patches 链接目前是 404；本方案只用 config + 已发布的 backports（按需），不依赖那个目录。
