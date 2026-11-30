---@alias BibTSMatch table<integer, TSNode[]>
---@alias BibEntryLike BibEntry|ZoteroEntry
---@alias BibScratchResult string|table<string, BibEntry>
---@alias BibJsonValue string|number|boolean|userdata|BibJsonObject|BibJsonValue[]|nil
---@alias BibJsonObject table<string, BibJsonValue>

---@class BibConcealMark
---@field col integer
---@field opts vim.api.keyset.set_extmark

---@class BibSqlite
---@field new fun(uri: string, opts?: {open_mode?: string, busy_timeout?: integer}): sqlite_db

---@class BibSqliteBackup

---@class BibSqliteDefs
---@field flags {ok: integer, done: integer}
---@field backup_init fun(destination: sqlite_blob, destination_name: string, source: sqlite_blob, source_name: string): BibSqliteBackup|nil
---@field backup_step fun(backup: BibSqliteBackup, pages: integer): integer
---@field backup_finish fun(backup: BibSqliteBackup): integer
---@field last_errmsg fun(connection: sqlite_blob): string

---@class BibZoteroItemRow
---@field itemID integer
---@field key string
---@field typeName string
---@field fieldName string
---@field value string

---@class BibAttachmentRow
---@field path string
---@field attachKey string

---@class BibNoteRow
---@field note string

---@class BibZoteroCreatorRow
---@field itemID integer
---@field firstName string|nil
---@field lastName string|nil
---@field creatorType string

---@class BibBackendLoaders
---@field bib fun(bufnr: integer): Backend|nil, string|nil
---@field zotero fun(): Backend|nil, string|nil
---@field search fun(bufnr: integer, zotero_only: boolean): Backend|nil, string|nil

---@class BibZoteroConfig
---@field database? string Path to zotero.sqlite

---@class BibConfig
---@field filetypes? string[] Filetypes to enable on
---@field zotero? BibZoteroConfig

---@class BibLspServer
---@field request fun(method: string, params: table, callback: BibLspCallback, _: table?): boolean
---@field notify fun(method: string, _: table?)
---@field is_closing fun(): boolean
---@field terminate fun()

---@alias BibLspResult lsp.InitializeResult|lsp.CompletionList|lsp.CompletionItem|lsp.Location|lsp.Hover|lsp.CodeAction[]|nil
---@alias BibLspCallback fun(err: lsp.ResponseError|nil, result?: BibLspResult)
---@alias BibLspRequest lsp.InitializeParams|BibLspParams|BibLspCompletionItem|lsp.CodeActionParams|lsp.ExecuteCommandParams|nil
---@alias BibLspHandler fun(params: BibLspRequest, callback: BibLspCallback)

---@class BibLspParams
---@field textDocument {uri: string}
---@field position {line: integer, character: integer}
---@field range? {start: {line: integer, character: integer}, ["end"]: {line: integer, character: integer}}

---@class BibLspCompletionItem: lsp.CompletionItem
---@field data? {bufnr: integer}
---@field textEdit? {newText: string}
---@field detail? string
---@field documentation? table
