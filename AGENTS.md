# Repository Guidelines

## General Guidelines
- すべての回答は日本語で行うこと。
- Codex セッションを開始したら、最初の実質的な作業に入る前に MATLAB バイナリのパスを必ずユーザーに確認すること。
- 以前のターンや過去セッションで MATLAB のパスが与えられていても、新しいセッションでは再確認すること。
- MATLAB を使うコマンド、テスト、パッケージング確認を実行する前に、当該セッションで確認したパスを使うこと。

## Project Structure & Module Organization
- 公開 MATLAB package は `+OnlineBSStool/` 配下に置く。
- アルゴリズム本体は `+OnlineBSStool/+algorithms/`、変換は `+OnlineBSStool/+transforms/`、後処理は `+OnlineBSStool/+postprocessing/`、指標は `+OnlineBSStool/+metrics/` に置く。
- 例は `examples/`、テストは `tests/`、補助文書は `docs/`、パッケージング関連メモは `packaging/` に置く。

## Build, Test, and Development Commands
- MATLAB の利用時は、必ずそのセッションでユーザーに確認したバイナリパスを用いること。
- テスト実行の基本形:
  - `<MATLAB_BIN> -batch "addpath(genpath(pwd)); results = runtests('tests'); disp(table(results));"`
- 単体の sanity check 例:
  - `<MATLAB_BIN> -batch "addpath(genpath(pwd)); help OnlineBSStool"`

## Coding Style & Naming Conventions
- MATLAB 標準の 4-space indentation を使う。
- 関数名・変数名は `lowerCamelCase`、クラス名は `UpperCamelCase` を使う。
- 公開 API にはヘルプコメントを付け、信号の shape 規約を明記すること。
- 時間領域信号は `numSamples x numChannels`、時間周波数領域信号は `numFrequencyBins x numFrames x numChannels` で統一すること。

## Testing Guidelines
- 変更後は可能な限り `tests/` を MATLAB で実行して検証すること。
- MATLAB が必要な検証を行う前に、そのセッションで MATLAB バイナリのパス確認が済んでいることを確認すること。
- テスト追加時は `matlab.unittest.TestCase` を用い、ファイル名は `Test<Feature>.m` とすること。

## Commit & Change Safety
- ユーザーの既存変更は勝手に巻き戻さないこと。
- 破壊的操作やユーザー変更の上書きが必要な場合は、事前に確認を取ること。
