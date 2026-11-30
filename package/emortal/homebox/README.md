# Homebox OpenWrt/LuCI 杞欢鍖?
鏈洰褰曟妸 [XGHeaven/homebox](https://github.com/XGHeaven/homebox) 浠?*棰勭紪璇?aarch64 浜岃繘鍒?*鏂瑰紡闆嗘垚杩?rtl9617c-immortalwrt 鍥轰欢銆?
## 鍐呭

| 鏂囦欢 | 璇存槑 |
| --- | --- |
| `Makefile` | OpenWrt 鍖呭畾涔夛紙`Package/homebox`锛屾棤缂栬瘧姝ラ锛岀洿鎺ュ畨瑁呴缂栬瘧浜岃繘鍒讹級 |
| `files-binary/homebox-aarch64` | 棰勭紪璇戦潤鎬佷簩杩涘埗锛坅arch64 GNU static-pie锛孯USTFLAGS `+crt-static`锛屾簮鐮?commit `b7bdbde`锛夛紝sha256 `5a72a8803d979455fcaee8071391cf7a1c026d1ff0b5667b8013a583ee4cd8e0` |
| `files-binary/static/` | 鍓嶇鏋勫缓浜х墿锛堝弬鑰冨壇鏈紱瀹為檯杩愯鏃惰祫婧愬凡鍐呭祵杩涗簩杩涘埗锛岀敱 `include_dir!` 鎵撳寘锛?|
| `files/homebox.init` | procd 寮€鏈鸿嚜鍚剼鏈紝璇诲彇 `/etc/config/homebox` |
| `files/homebox.config` | UCI 榛樿閰嶇疆锛坋nabled=1, host=0.0.0.0, port=3300锛?|
| `files/uci-defaults-homebox` | 棣栨瀹夎鏃舵斁琛岄槻鐏 LAN 3300 绔彛 |

## 杩愯

鍥轰欢鍚姩鍚?homebox 鑷姩鐩戝惉 `0.0.0.0:3300`锛屾祻瑙堝櫒璁块棶 `http://<璺敱鍣↖P>:3300` 鍗冲彲浣跨敤銆岀綉缁滄祴閫?/ LLM 娴嬮€熴€嶃€?
```
/etc/init.d/homebox start|stop|restart|enable|disable
uci set homebox.general.port='3300'; uci commit homebox; /etc/init.d/homebox restart
```

## 浜岃繘鍒跺啀鏋勫缓鏂规硶锛堝湪 WSL 涓級

```sh
rustup target add aarch64-unknown-linux-gnu
apt install gcc-aarch64-linux-gnu
cd server
CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER=aarch64-linux-gnu-gcc \
RUSTFLAGS="-C target-feature=+crt-static" \
HOMEBOX_ENV=production cargo build --locked --release --target aarch64-unknown-linux-gnu
cp target/aarch64-unknown-linux-gnu/release/homebox <鏈洰褰?/files-binary/homebox-aarch64
```

> 璇存槑锛氶€夌敤 GNU 闈欐€侀摼鎺ワ紙static-pie锛夎€岄潪 musl锛屾槸鍥犱负 rust 鑷甫鐨?aarch64-musl self-contained 鐩爣涓?Ubuntu glibc 浜ゅ弶 gcc 缁勫悎浼氬嚭鐜?`__memcpy_chk` 鏈畾涔夊紩鐢紱GNU static-pie 浜х墿鍚屼负鍏ㄩ潤鎬併€侀浂杩愯鏃朵緷璧栵紝鏁堟灉绛夊悓銆?
