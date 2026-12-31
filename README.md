# ZWRT-G7615AV5-action

只存**构建配方**的 GitHub Actions 仓库：不保存源码，每次运行在 runner 上从
[`fxfall/ZWRT`](https://github.com/fxfall/ZWRT)（`master`）拉取源码，只为 **ZTE ZXHN G7615AV5** 云编译 ZWRT 固件。

## 仓库里的文件

| 文件 | 说明 |
|---|---|
| `.github/workflows/build-g7615av5.yml` | 云编译工作流：拉源码 → 装依赖 → `feeds` → `make defconfig` → 断言只选中 `zte_g7615av5` → `make download` → `make -j` → 收集 `*g7615av5*` 产物 |
| `configs/g7615av5.config` | 构建种子配置：前三行锁定机型（勿改）；显式列入 `package/fxfall`、`package/zte` 中支持 G7615AV5 的全部包及其依赖（剔除不适用/冲突项，原因写在文件末尾） |

## 触发编译

**Actions** → **Build ZWRT G7615AV5 firmware** → **Run workflow**（分支选 `main`）：

| 输入 | 说明 |
|---|---|
| `source_ref` | 要拉取的 `fxfall/ZWRT` 版本：分支名 / 标签 / 完整 40 位 SHA；**留空 = 跟随 `master` 最新** |
| `release_tag` | 可选，填如 `v1.0.0` 则同时创建 GitHub Release；留空只上传 artifact |

也可以推 `v*` 标签自动触发。首次构建约 60–100 分钟。

## 产物

- `zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin` — 在线升级（`sysupgrade -n`）
- `zwrt-zte-zx279133-zte_g7615av5-initramfs.itb` — 内存引导包（TTL / TFTP）
- `selected-packages.txt` — 本次实际选中的全部包
- `BUILD-INFO.txt` — 上游 commit、构建配方 commit 等
- `SHA256SUMS.txt` — 校验值

Artifact 名：`zwrt-g7615av5-<run_number>-<上游短SHA>`。

## 调整功能

编辑 `configs/g7615av5.config`（网页或本地改完 push 到 `main`）：
前三行设备配置不动；要增删功能，在对应分组增删 `CONFIG_PACKAGE_<包名>=y` 行（依赖一般由 `make defconfig` 自动补齐，关键的直接依赖已显式列出）。再手动 Run workflow。

## 说明

- 本仓库为**普通公开仓库（非 fork）**，没有 forked from 标记，上游不会覆盖它。
- 编译缓存：工作流自动缓存 `src/dl`（源码包）与 `src/.ccache`（ccache 编译对象，上限 2 GB），改配置加包后同源码版本可大幅复用；缓存 key 按上游短 SHA + 配置哈希区分，前缀回退。
- 源码请见上游 [`fxfall/ZWRT`](https://github.com/fxfall/ZWRT)；上游更新只需重跑 workflow（或固定 `source_ref`）。
- 刷机有风险，请先备份原厂全部分区，并确认固件 SHA256。
