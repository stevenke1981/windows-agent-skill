# ADR-001：Engines 作為 Git Submodule

**狀態：** 已接受

## 決定

將三個 Fork 的引擎（Windows-Use、cua_skill、PowerSkills）以 git submodule 形式管理，而非 vendor 複製。

## 理由

- 保留上游 PR/merge 的路徑
- 明確的版本追蹤（submodule commit hash）
- 授權歸屬清晰
- 儲存庫體積較小

## 取捨

- 貢獻者首次需執行 `git submodule update --init --recursive`
- `install.ps1` 自動處理此步驟

## 替代方案（已否決）

**Vendor 複製：** 失去上游追蹤，授權問題複雜，與上游更新困難。
