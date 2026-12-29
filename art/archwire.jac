graph layers {
    main;

    """What every picture is painted with, and the world's kinds of ground."""
    layer brush { paint | ground; }

    """What is painted, and who."""
    layer pictures { back | flora | props | extra | hero | foes | kept; }

    """What is heard, what bursts, and where everything stands."""
    layer rest { effects | music | sound | world; }
}

graph spaces {
    space tools: cpython { entry main; }

    app art { run tools; }
}

graph import {
    edge Paint: brush --> pictures | rest | main;
    edge Parts: pictures | rest --> main;
    paint ++> ground {
        Sheet,
        curve,
        hexc,
        kuwahara,
        noise,
        ramp,
        rng,
        smooth,
        stroke,
        strokes,
    }
    paint ++> back {
        OUT,
        Sheet,
        curve,
        fill,
        hexc,
        kuwahara,
        mix,
        noise,
        ramp,
        rng,
        save_rgba,
        smooth,
        spread,
        stroke,
        strokes,
    }
    ground ++> back { KINDS }
    paint ++> effects { OUT }
    paint ++> foes { OUT, Sheet, curve, fill, hexc, mix, rng, stroke, strokes }
    paint ++> props {
        OUT,
        Sheet,
        curve,
        fill,
        hexc,
        mix,
        noise,
        ramp,
        rng,
        smooth,
        stroke,
        strokes,
    }
    ground ++> props { KINDS }
    foes ++> props { circle, BRASS, SOOT, EYE, HOT }
    paint ++> extra {
        OUT,
        Sheet,
        curve,
        fill,
        hexc,
        kuwahara,
        mix,
        noise,
        ramp,
        rng,
        save_rgba,
        smooth,
        stroke,
        strokes,
    }
    ground ++> extra { KINDS }
    props ++> extra { candle }
    paint ++> flora {
        Sheet,
        curve,
        fill,
        hexc,
        kuwahara,
        mix,
        noise,
        ramp,
        rng,
        smooth,
        stroke,
        strokes,
    }
    ground ++> flora { KINDS }
    paint ++> hero {
        OUT,
        Sheet,
        curve,
        fill,
        hexc,
        mix,
        noise,
        ramp,
        smooth,
        stroke,
        strokes,
    }
    paint ++> kept {
        OUT,
        Sheet,
        curve,
        fill,
        hexc,
        noise,
        smooth,
        spread,
        stroke,
        strokes,
    }
    foes ++> kept { eye }
    paint ++> music { OUT }
    paint ++> sound { OUT, rng }
    paint ++> world { ROOT, rng }
    paint ++> main { ROOT }
    ground ++> main;
    back ++> main;
    flora ++> main;
    props ++> main;
    extra ++> main;
    hero ++> main;
    foes ++> main;
    kept ++> main;
    effects ++> main;
    music ++> main;
    sound ++> main;
    world ++> main;
}
