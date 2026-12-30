impl main(asked: list[str]) -> int {
    if not asked or asked[0] not in PARTS {
        print("Say what to make:", ", ".join(PARTS));
        return 2;
    }
    if not os.path.isfile(os.path.join(ROOT, "world.scene")) {
        print(
            "Run this from the game's art directory: there is no world.scene in", ROOT
        );
        return 2;
    }
    PARTS[asked[0]].run(asked[1:]);
    return 0;
}
