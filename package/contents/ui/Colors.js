.pragma library

var list = [
    { id: "" },
    { id: "yellow", background: "#f4e6a2", text: "#2a2409" },
    { id: "green", background: "#cfe9d4", text: "#11271a" },
    { id: "blue", background: "#d3e2f4", text: "#111e2e" },
    { id: "pink", background: "#f3d5dc", text: "#2d1118" },
    { id: "lilac", background: "#e1d8f2", text: "#1d1530" },
    { id: "graphite", background: "#2c2f36", text: "#eceef2" }
]

function find(id) {
    for (var i = 0; i < list.length; i++)
        if (list[i].id === id && list[i].background)
            return list[i]
    return null
}
