graph layers {
    """What is known of the world and of what the player has done."""
    layer lore { parts | tale | lands | looks; }

    """Everyone and everything that moves by the rules."""
    layer cast { hero | foes | boss | finds; }

    screen | rules | main | trial | page;
}

graph spaces {
    space desktop: native { entry main; trial; }
    space web: wasm { entry main; }
    space page: browser { entry page; }

    app Wick { serve page, web; }

    app window { run desktop; }
}

graph import {
    edge Lore: lore --> cast | screen | rules | main;
    edge Cast: cast --> rules;

    parts ++> main {
        Foe,
        Ember,
        Jar,
        Gift,
        Perch,
        Thorn,
        Sign,
        Gate,
        Land,
        Tyrant,
        Frame,
        Back,
    }
    looks ++> main { LOOKS }
    tale ++> hero { Tale, STEP, HEAL }
    tale ++> foes | boss { Tale, STEP, MOST_WAX }
    tale ++> finds { Tale, STEP }
    tale ++> screen { Tale, MOST_WAX, HEAL }
    tale ++> rules { Tale, STEP }
    lands ++> rules { PLACES }
    hero ++> foes | boss | finds | rules { Hero }
    foes ++> boss | finds { Foes, meets }
    foes ++> rules { Foes }
    boss ++> rules { Boss, LIFE }
    finds ++> rules { Finds }
    screen ++> rules { Screen }
    rules ++> main { Wick, KEYS, BUTTONS }
    rules ++> trial { Wick, KEYS }
    main ++> trial { world }
}
