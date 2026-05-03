#!/usr/bin/env bash
#
# create_constant_top.sh
#
# TouchDesigner のネットワークエディタ上に Constant TOP ノードを
# 自動配置するための Mac 用スクリプト。
#
# 手順:
#   1. 現在の画面をスクリーンショットで保存
#   2. TouchDesigner をアクティブにする
#   3. ネットワークエディタの中央でダブルクリックして OP Create ダイアログを開く
#   4. "Constant" を検索して TOP の Constant をクリック
#   5. 配置後の画面をスクリーンショットで保存
#
# 必要なツール:
#   - screencapture (macOS 標準)
#   - cliclick      (brew install cliclick)
#   - osascript     (macOS 標準)
#
# 使い方:
#   chmod +x create_constant_top.sh
#   ./create_constant_top.sh
#
# 配置位置などはお使いの解像度・ウィンドウ配置に合わせて
# CLICK_X / CLICK_Y を調整してください。

set -euo pipefail

# ---- 設定 ----------------------------------------------------------------

# スクリーンショット保存先
OUTPUT_DIR="${HOME}/Desktop/td_screenshots"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
BEFORE_PNG="${OUTPUT_DIR}/before_${TIMESTAMP}.png"
AFTER_PNG="${OUTPUT_DIR}/after_${TIMESTAMP}.png"

# ネットワークエディタ上でダブルクリックする座標
# 画面中央付近にしておくと無難。環境に合わせて調整。
CLICK_X=800
CLICK_Y=500

# 各操作の待ち時間 (秒)
WAIT_AFTER_ACTIVATE=0.8
WAIT_AFTER_DOUBLECLICK=0.6
WAIT_AFTER_TYPE=0.4
WAIT_BEFORE_FINAL_SHOT=0.8

# ---- 事前チェック -------------------------------------------------------

require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "エラー: '$1' が見つかりません。" >&2
    if [[ "$1" == "cliclick" ]]; then
      echo "       'brew install cliclick' でインストールしてください。" >&2
    fi
    exit 1
  fi
}

require_cmd screencapture
require_cmd cliclick
require_cmd osascript

mkdir -p "${OUTPUT_DIR}"

# ---- 1. 現在の画面を確認 ------------------------------------------------

echo "[1/5] 現在の画面をスクリーンショット: ${BEFORE_PNG}"
screencapture -x "${BEFORE_PNG}"

# ---- 2. TouchDesigner をアクティブにする -------------------------------

echo "[2/5] TouchDesigner をアクティブにする"
osascript <<'APPLESCRIPT'
tell application "System Events"
    if (exists process "TouchDesigner") then
        set frontmost of process "TouchDesigner" to true
    else
        error "TouchDesigner が起動していません。先に TouchDesigner を開いてください。"
    end if
end tell
APPLESCRIPT

sleep "${WAIT_AFTER_ACTIVATE}"

# ---- 3. ネットワークエディタ上でダブルクリック --------------------------

echo "[3/5] (${CLICK_X}, ${CLICK_Y}) でダブルクリックして OP Create ダイアログを開く"
# cliclick: dc:x,y でダブルクリック
cliclick "dc:${CLICK_X},${CLICK_Y}"
sleep "${WAIT_AFTER_DOUBLECLICK}"

# ---- 4. "Constant" を検索して TOP の Constant をクリック ----------------

# OP Create ダイアログはキーボード入力で絞り込みができる。
# "constant" と入力すると Constant 系のオペレーターに絞り込まれるので、
# TOP タブに切り替えてから Constant を選択する。

echo "[4/5] 'constant' を入力してフィルタリング"
# t:文字列 で文字列入力
cliclick "t:constant"
sleep "${WAIT_AFTER_TYPE}"

# Return で選択中のオペレーターを配置
# (OP Create ダイアログは絞り込み後、Return で先頭候補を配置できる)
echo "      Return キーで Constant TOP を配置"
cliclick "kp:return"
sleep "${WAIT_BEFORE_FINAL_SHOT}"

# ---- 5. 配置後の画面を確認 ---------------------------------------------

echo "[5/5] 配置後の画面をスクリーンショット: ${AFTER_PNG}"
screencapture -x "${AFTER_PNG}"

echo
echo "完了しました。"
echo "  before: ${BEFORE_PNG}"
echo "  after : ${AFTER_PNG}"
echo
echo "ノードが配置されていない場合は以下を確認してください:"
echo "  - TouchDesigner のウィンドウが前面にあるか"
echo "  - CLICK_X / CLICK_Y がネットワークエディタ内を指しているか"
echo "  - OP Create ダイアログで TOP タブが表示されているか"
echo "    (TOP 以外がアクティブだと CHOP/SOP の Constant が作られる場合あり)"
