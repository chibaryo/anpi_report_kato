#!/usr/bin/env bash
# 3社 × dev/prod の flavor のビルド行列。1つでも失敗したら非0で終わる。
#
# 使い方:
#   bash tool/build_flavors.sh            # 6 flavor の debug APK
#   bash tool/build_flavors.sh --ios      # 上に加えて iOS（--no-codesign）
#   bash tool/build_flavors.sh --release  # 上に加えて Prod 3つの release APK（署名鍵は読まない）
#
# 設定は config/<flavor>.json.example だけを使う（実際の値の config/<flavor>.json は読まない・出力しない）。
set -u
cd "$(dirname "$0")/.."

FLAVORS=(katosanshoDev katosanshoProd saikoDev saikoProd tsurumiDev tsurumiProd)
PROD_FLAVORS=(katosanshoProd saikoProd tsurumiProd)
DO_IOS=0
DO_RELEASE=0
for arg in "$@"; do
  case "$arg" in
    --ios) DO_IOS=1 ;;
    --release) DO_RELEASE=1 ;;
    *) echo "不明な引数: $arg" >&2; exit 2 ;;
  esac
done

RESULTS=()
FAILED=0

# run <ラベル> <コマンド...>: 実行して成否と所要時間を記録する
run() {
  local label="$1"; shift
  local start=$SECONDS
  echo "=== $label ==="
  if "$@"; then
    RESULTS+=("OK    $label ($((SECONDS - start))s)")
  else
    RESULTS+=("FAIL  $label ($((SECONDS - start))s)")
    FAILED=1
  fi
}

for f in "${FLAVORS[@]}"; do
  run "android debug $f" flutter build apk --debug --flavor "$f" --dart-define-from-file="config/$f.json.example"
done

if [ "$DO_IOS" -eq 1 ]; then
  # iOS は xcodebuild -list にあるスキームだけ flavor 付きでビルドする。
  SCHEMES="$(xcodebuild -list -workspace ios/Runner.xcworkspace 2>/dev/null)"
  for f in "${FLAVORS[@]}"; do
    if printf '%s\n' "$SCHEMES" | grep -qx "[[:space:]]*$f"; then
      run "ios debug $f" flutter build ios --no-codesign --debug --flavor "$f" --dart-define-from-file="config/$f.json.example"
    else
      RESULTS+=("SKIP  ios debug $f (スキームが無い)")
    fi
  done
  # flavor 化されていない iOS（Runner スキーム）。加藤産商の本番 ID のまま。
  run "ios debug Runner(flavor無し, katosanshoProd の設定)" flutter build ios --no-codesign --debug --dart-define-from-file="config/katosanshoProd.json.example"
fi

if [ "$DO_RELEASE" -eq 1 ]; then
  for f in "${PROD_FLAVORS[@]}"; do
    run "android release $f" flutter build apk --release --flavor "$f" --dart-define-from-file="config/$f.json.example"
  done
fi

echo
echo "===== 結果 ====="
printf '%s\n' "${RESULTS[@]}"
exit "$FAILED"
