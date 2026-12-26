# yaml2mk.awk: turn project.yml into Make variables.
#
# Supported YAML subset (anything else is an error):
#   # comment                     full-line or trailing (after whitespace)
#   key: value                    top-level scalar        -> KEY := value
#   section:                      opens a section
#     key: value                  indented scalar         -> SECTION_KEY := value
#     key: [a, b, c]              inline list             -> SECTION_KEY := a b c
#   Values may be quoted with '...' or "...".
#
# Names are upper-cased, and characters other than [A-Za-z0-9_] become '_'.
# Output also lists every variable in CONFIG_VARS, for `make config`.
#
# POSIX awk only (works with gawk, mawk, BSD awk).

function fail(msg) {
    printf "%s:%d: %s\n", FILENAME, FNR, msg > "/dev/stderr"
    failed = 1
    exit 1
}

function trim(s) {
    sub(/^[ \t]+/, "", s)
    sub(/[ \t]+$/, "", s)
    return s
}

function mkname(s) {
    s = toupper(s)
    gsub(/[^A-Z0-9_]/, "_", s)
    return s
}

function unquote(s) {
    if (s ~ /^".*"$/ || s ~ /^'.*'$/)
        return substr(s, 2, length(s) - 2)
    return s
}

# Escape characters that are special inside a Make assignment
function mkescape(s) {
    gsub(/\$/, "$$", s)
    gsub(/#/, "\\#", s)
    return s
}

function value(raw,    n, i, parts, out, item) {
    raw = trim(raw)
    if (raw ~ /^\[.*\]$/) {
        raw = substr(raw, 2, length(raw) - 2)
        n = split(raw, parts, ",")
        out = ""
        for (i = 1; i <= n; i++) {
            item = unquote(trim(parts[i]))
            if (item == "") continue
            if (item ~ /[ \t]/) fail("list items may not contain spaces: '" item "'")
            out = (out == "" ? item : out " " item)
        }
        return out
    }
    if (raw ~ /^[\[{|>]/) fail("unsupported YAML value: " raw)
    return unquote(raw)
}

function emit(name, val) {
    if (name in seen) fail("duplicate key: " name)
    seen[name] = 1
    vars = (vars == "" ? name : vars " " name)
    printf "%s := %s\n", name, mkescape(val)
}

# Drop a trailing comment: '#' after whitespace, outside a quoted value.
# A quote opens only at the start of a value, so "don't" is plain text.
function uncomment(s,    i, c, prev, q) {
    q = ""
    prev = " "
    for (i = 1; i <= length(s); i++) {
        c = substr(s, i, 1)
        if (q != "") { if (c == q) q = "" }
        else if (c == "#" && prev ~ /[ \t]/) return substr(s, 1, i - 1)
        else if ((c == "\"" || c == "'") && prev ~ /[ \t,\[]/) q = c
        prev = c
    }
    return s
}

BEGIN {
    section = ""
    vars = ""
    print "# Generated from project.yml by flow/config/yaml2mk.awk. Do not edit."
}

{
    line = $0
    sub(/\r$/, "", line)

    line = uncomment(line)
    if (line ~ /^[ \t]*$/) next
    if (line ~ /^---[ \t]*$/) next
    if (line ~ /\t/ && line ~ /^[ \t]*\t/) fail("tabs are not allowed for indentation")

    match(line, /^ */)
    indent = RLENGTH
    body = substr(line, indent + 1)

    if (body ~ /^- /) fail("block lists are not supported; use inline [a, b]")
    if (body !~ /^[A-Za-z0-9_.-]+:/) fail("expected 'key: value', got: " body)

    colon = index(body, ":")
    key = substr(body, 1, colon - 1)
    rest = trim(substr(body, colon + 1))

    if (indent == 0) {
        if (rest == "") { section = mkname(key); next }
        section = ""
        emit(mkname(key), value(rest))
    } else {
        if (section == "") fail("indented key without a section: " key)
        if (rest == "") fail("only two levels are supported: " key)
        emit(section "_" mkname(key), value(rest))
    }
}

END {
    if (failed) exit 1
    printf "CONFIG_VARS := %s\n", vars
}
