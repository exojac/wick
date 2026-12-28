impl Tale.read(saved: dict[str, any]) {
    self.most = int(saved.get("most", 5));
    self.health = self.most;
    self.embers = int(saved.get("embers", 0));
    self.skills = {str(one) for one in saved.get("skills", [])};
    self.taken = {str(one) for one in saved.get("taken", [])};
    self.opened = {str(one) for one in saved.get("opened", [])};
    self.seen = {str(one) for one in saved.get("seen", [])};
    self.trod = {str(one) for one in saved.get("trod", [])};
    self.home = str(saved.get("home", ""));
    self.won = bool(saved.get("won", False));
}

impl Tale.written -> dict[str, any] {
    return {
        "most": self.most,
        "embers": self.embers,
        "skills": sorted(self.skills),
        "taken": sorted(self.taken),
        "opened": sorted(self.opened),
        "seen": sorted(self.seen),
        "trod": sorted(self.trod),
        "home": self.home,
        "won": self.won,
    };
}

impl Tale.keep(stage: Stage) {
    stage.keep(self.written());
}

impl Tale.announce(title: str, under: str) {
    (self.title, self.under, self.shown) = (title, under, 0.0);
}

impl Tale.say(words: str) {
    if self.words != words {
        (self.words, self.worded) = (words, 0.0);
    }
}

impl Tale.tick {
    self.clock += STEP;
    self.shown += STEP;
    self.worded += STEP;
    self.shake = 0.0;
    self.dark = max(0.0, min(1.0, self.dark + self.going * STEP));
}
