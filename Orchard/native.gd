extends Node
## The phone's side of the game: purchases, rewarded ads, analytics, reminders, the rating card
## and required updates, through the Android plugin (android_plugin/, "MergeKeeper"). On a
## computer or the web there is no plugin: purchases and ads then succeed at once (as on the first
## game's website) so everything can be tried, and the rest does nothing.

signal billing_ready(ok: bool, prices: Dictionary)
signal purchased(product: String, token: String, order: String)
signal purchase_pending(product: String)
signal purchase_failed(product: String, code: int, message: String)
signal consumed(token: String, ok: bool)
signal ads_consent(can_request_ads: bool, status: int, privacy_options: bool)
signal ad_ready(loaded: bool, code: int)
signal ad_start_failed(step: String, why: String)
signal ad_finished(placement: String, rewarded: bool)
signal ad_failed(placement: String, message: String)
signal notify_permission(granted: bool)
signal review_done(shown: bool)
signal update_state(availability: int, version_code: int, started: bool)
signal update_declined(code: int)

var plugin: Object = null
var store_ready := false
var prices := {}

func _init():
    if Engine.has_singleton("MergeKeeper"):
        plugin = Engine.get_singleton("MergeKeeper")
        plugin.connect("billing_ready", func(ok, json):
            store_ready = ok
            var parsed = JSON.parse_string(json)
            prices = parsed if parsed is Dictionary else {}
            billing_ready.emit(ok, prices))
        plugin.connect("purchased", func(p, t, o): purchased.emit(p, t, o))
        plugin.connect("purchase_pending", func(p): purchase_pending.emit(p))
        plugin.connect("purchase_failed", func(p, c, m): purchase_failed.emit(p, c, m))
        plugin.connect("consumed", func(t, ok): consumed.emit(t, ok))
        plugin.connect("ads_consent", func(a, s, o): ads_consent.emit(a, s, o))
        plugin.connect("ad_ready", func(l, c): ad_ready.emit(l, c))
        plugin.connect("ad_start_failed", func(st, w): ad_start_failed.emit(st, w))
        plugin.connect("ad_finished", func(p, r): ad_finished.emit(p, r))
        plugin.connect("ad_failed", func(p, m): ad_failed.emit(p, m))
        plugin.connect("notify_permission", func(g): notify_permission.emit(g))
        plugin.connect("review_done", func(s): review_done.emit(s))
        plugin.connect("update_state", func(a, v, s): update_state.emit(a, v, s))
        plugin.connect("update_declined", func(c): update_declined.emit(c))

func on_phone() -> bool:
    return plugin != null

# --- purchases
func store_start(products: Array) -> void:
    if plugin: plugin.billingStart(",".join(products))
    else:
        store_ready = true
        billing_ready.emit.call_deferred(true, {})

func buy(product: String) -> void:
    if plugin: plugin.billingBuy(product)
    else: purchased.emit.call_deferred(product, "test-%d" % Time.get_ticks_usec(), "")

func consume(token: String) -> void:
    if plugin: plugin.billingConsume(token)
    else: consumed.emit.call_deferred(token, true)

func restore() -> void:
    if plugin: plugin.billingRestore()

# --- rewarded ads
func ads_start(testing: bool) -> void:
    if plugin: plugin.adsStart(testing)
    else: ads_consent.emit.call_deferred(true, 0, false)

func ad_is_ready() -> bool:
    return plugin.adReady() if plugin else true

func show_ad(placement: String) -> void:
    if plugin: plugin.adShow(placement)
    else: ad_finished.emit.call_deferred(placement, true)

func privacy_options() -> void:
    if plugin: plugin.adsPrivacyOptions()

func consent_values() -> String:
    return plugin.consentValues() if plugin else ""

# --- analytics
func analytics_built() -> bool:
    return plugin.analyticsBuilt() if plugin else false

func analytics_enabled(on: bool) -> void:
    if plugin: plugin.analyticsEnabled(on)

func analytics_event(name: String, params: Dictionary) -> void:
    if plugin: plugin.analyticsEvent(name, JSON.stringify(params))

# --- reminders
func notify_allowed() -> bool:
    return plugin.notifyAllowed() if plugin else false

func notify_ask() -> void:
    if plugin: plugin.notifyAsk()
    else: notify_permission.emit.call_deferred(false)

func notify_schedule(id: int, title: String, body: String, seconds: int) -> void:
    if plugin: plugin.notifySchedule(id, title, body, seconds)

func notify_cancel_all() -> void:
    if plugin: plugin.notifyCancelAll()

# --- rating, updates, back button
func review() -> void:
    if plugin: plugin.reviewRequest()
    else: review_done.emit.call_deferred(false)

func update_check() -> void:
    if plugin: plugin.updateCheck()

func reminder_opened() -> int:
    return plugin.reminderOpened() if plugin else 0

func open_store() -> void:
    if plugin: plugin.openStore()

func minimize() -> void:
    if plugin: plugin.minimize()

func version_code() -> int:
    return plugin.versionCode() if plugin else 0
