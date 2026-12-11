.pragma library

function block(type, prefix, text, level, done) {
    return { type: type, prefix: prefix, text: text, level: level || 0, done: !!done }
}

function fromLine(line) {
    let m
    if (!line.trim()) return block("empty", "", "")
    if ((m = line.match(/^(#{1,6})\s+(.*)$/))) return block("heading", m[1] + " ", m[2], m[1].length)
    if ((m = line.match(/^(\s*[-*+]\s+)\[([ xX])\]\s+(.*)$/))) return block("task", m[1], m[3], 0, m[2] !== " ")
    if ((m = line.match(/^(\s*[-*+]\s+)(.*)$/))) return block("bullet", m[1], m[2])
    if ((m = line.match(/^(\s*\d+[.)]\s+)(.*)$/))) return block("numbered", m[1], m[2])
    if ((m = line.match(/^(>\s?)(.*)$/))) return block("quote", m[1], m[2])
    return block("text", "", line)
}

function parse(text) {
    const blocks = []
    let inCode = false
    const lines = text.length ? text.replace(/\r/g, "").replace(/\n$/, "").split("\n") : []
    for (const line of lines) {
        if (/^\s*(```|~~~)/.test(line)) {
            inCode = !inCode
            blocks.push(block("code", "", line))
        } else
            blocks.push(inCode ? block("code", "", line) : fromLine(line))
    }
    return blocks
}

function toLine(b) {
    if (b.type === "task") return b.prefix + "[" + (b.done ? "x" : " ") + "] " + b.text
    return b.prefix + b.text
}

function serialize(blocks) {
    return blocks.map(toLine).join("\n") + "\n"
}

function create(text) {
    return /^(#{1,6}\s|[-*+]\s|\d+[.)]\s|>)/.test(text) ? fromLine(text) : block("task", "- ", text)
}

function convert(b, type) {
    const indent = (b.prefix.match(/^\s*/) || [""])[0]
    const prefixes = { task: indent + "- ", bullet: indent + "- ", heading: "## ", text: "" }
    return block(type, prefixes[type], b.text, type === "heading" ? 2 : 0, false)
}

function convertLine(line, type) {
    const m = line.match(/^(\s*)(?:[-*+]\s+\[[ xX]\]\s+|[-*+]\s+|\d+[.)]\s+|#{1,6}\s+|>\s?)?/)
    const prefixes = { task: "- [ ] ", bullet: "- ", heading: "## ", text: "" }
    return (type === "heading" ? "" : m[1]) + prefixes[type] + line.substring(m[0].length)
}

function freeTitle(text, fallback) {
    const m = text.match(/^\s*#[ \t]+([^\n]+)/)
    return m ? m[1].trim() : fallback
}

function withoutTitle(text) {
    return text.replace(/^\s*#[ \t]+[^\n]*\n*/, "")
}
