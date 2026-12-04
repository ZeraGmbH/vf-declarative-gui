pragma Singleton
import QtQuick 2.14

Item {
    // Cache of parsed ACT_MulResult strings, one entry per entity.
    // The raw string is kept so that an unchanged re-send does not trigger a
    // re-parse (component updates emit valueChanged unconditionally) and so
    // that all QML consumers of the same entity share one parse result. The
    // string grows unbounded during continuous measurements, so parsing it
    // over and over is expensive on slow targets.
    property var cache: [] // [{entity, raw, parsed}], at most 8 entries

    function getMulResults(entity) {
        let raw = entity.ACT_MulResult
        for(let i = 0; i < cache.length; ++i) {
            if(cache[i].entity === entity) {
                if(cache[i].raw === raw)
                    return cache[i].parsed // unchanged since the last parse
                cache[i] = {entity: entity, raw: raw, parsed: JSON.parse(raw)}
                return cache[i].parsed
            }
        }
        if(cache.length >= 8)
            cache = [] // make room (rare); re-evaluates dependent bindings once
        let parsed = JSON.parse(raw)
        cache.push({entity: entity, raw: raw, parsed: parsed})
        return parsed
    }
}
