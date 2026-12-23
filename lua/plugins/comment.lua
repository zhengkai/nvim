return {
	"nvim-mini/mini.comment",
	version = false,
	opts = {
		mappings = {
			comment = "", -- 保留 // 给整行注释，避免两个普通模式映射互相覆盖
			comment_line = "//",
			comment_visual = "//",
			textobject = "gc",
		},
	},
}
