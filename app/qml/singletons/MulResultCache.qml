pragma Singleton
import QtQuick 2.14

Item {
    // Cache of parsed ACT_MulResult strings, one entry per entity.
    // The raw string is kept so that an unchanged re-send does not trigger a
    // re-parse (component updates emit valueChanged unconditionally) and so
    // that all QML consumers of the same entity share one parse result. The
    // string grows unbounded during continuous measurements, so parsing it
    // over and over is expensive on slow targets.
    // Note: the store must be a plain JS object - mutating it while a
    // dependent binding is being evaluated must not write to a QObject
    // property (the engine treats that as a binding loop). Callers keep a
    // direct dependency on entity.ACT_MulResult, so cache updates need no
    // invalidation of their own.
    property var cache: ({entries: []})

    function getMulResults(entity) {
        let raw = entity.ACT_MulResult
        let entries = cache.entries
        for(let i = 0; i < entries.length; ++i) {
            if(entries[i].entity === entity) {
                if(entries[i].raw === raw)
                    return entries[i].parsed // unchanged since the last parse
                entries[i] = {entity: entity, raw: raw, parsed: JSON.parse(raw)}
                return entries[i].parsed
            }
        }
        if(entries.length >= 8)
            cache.entries = [] // make room (rare)
        let parsed = JSON.parse(raw)
        cache.entries.push({entity: entity, raw: raw, parsed: parsed})
        return parsed
    }
}
