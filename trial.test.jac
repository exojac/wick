test "Wick can carry the light to the end" {
    bot = ready();
    count = bot.walk(ROAD);
    for line in bot.said {
        print(line);
    }
    print("minutes", round(bot.trial.tick / 3600.0, 1));
    assert count == len(ROAD);
    assert bot.rules.tale.won;
    assert bot.rules.tale.skills == {"draft", "drip", "updraft"};
}
