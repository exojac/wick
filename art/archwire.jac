graph layers {
    """How the pictures are painted, and what each file of them paints."""
    layer art { paint | ground | flora | back | hero | world; }
}

graph spaces {
    space tools: python { entry world; }
}

graph import {
    paint --> back { * }
    ground --> back { KINDS }
    paint --> ground { * }
    paint --> flora { * }
    ground --> flora { KINDS }
    paint --> hero { * }
    paint --> world { rng }
    paint --> foes { * }
    paint --> props { * }
    ground --> props { KINDS }
    foes --> props { BRASS, EYE, HOT, SOOT, circle }
    paint --> effects { OUT }
    paint --> music { * }
    paint --> sound { * }
    paint --> kept { * }
    foes --> kept { eye }
    paint --> extra { * }
    ground --> extra { KINDS }
    props --> extra { candle }
}
