impl val(v) -> any {
    if isinstance(v, `str) {
        return f"\"{v}\"";
    }
    return `str(v);
}

impl run(want: list[str]) {
    for (n, f) in FX.items() {
        open(os.path.join(OUT, "fx", n + ".effect"), "w").write(
            "format = 1\n" + "".join(f"{k} = {val(v)}\n" for (k, v) in f.items())
        );
    }
    open(os.path.join(OUT, "shard.material"), "w").write(
        "format = 1\nbase = \"props/shard\"\n"
    );
}
