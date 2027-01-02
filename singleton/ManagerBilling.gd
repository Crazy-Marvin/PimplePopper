extends Node


# https://developer.android.com/reference/com/android/billingclient/api/BillingClient.ConnectionState
const DISCONNECTED: int = 0

var payment

func _ready():
	if Engine.has_singleton("GodotGooglePlayBilling"):
		payment = Engine.get_singleton("GodotGooglePlayBilling")
		
		payment.connect("connected", self, "_on_connected") # No params
		payment.connect("billing_resume", self, "_on_billing_resume") # No params
		payment.connect("connect_error", self, "_on_error") # Response ID (int), Debug message (string)
		payment.connect("purchases_updated", self, "_on_purchases_updated") # Purchases (Dictionary[])
		payment.connect("purchase_error", self, "_on_error") # Response ID (int), Debug message (string)
		payment.connect("sku_details_query_completed", self, "_on_sku_details_query_completed") # SKUs (Dictionary[])
		payment.connect("query_purchases_response", self, "_on_query_purchases_response") # Result (Dictionary)
		
		payment.startConnection()
	else:
		print("Android IAP support is not enabled. Make sure you have enabled 'Custom Build' and the GodotGooglePlayBilling plugin in your Android export settings! IAP will not work.")


func _on_connected():
	payment.querySkuDetails(["remove_ads"], "inapp") # "subs" for subscriptions
	payment.queryPurchases("inapp")


# Finds purchases that were completed while the game was in the background, e.g.
# with a delayed payment method, and connects again if the connection was lost.
func _on_billing_resume():
	if payment.isReady():
		_on_connected()
	elif payment.getConnectionState() == DISCONNECTED:
		payment.startConnection()


func _on_error(response_code: int, debug_message: String):
	print("Billing error %s: %s" % [response_code, debug_message])


# Restores purchases, e.g. after the game was reinstalled.
func _on_query_purchases_response(query_result: Dictionary):
	if query_result.status == OK:
		_on_purchases_updated(query_result.purchases)
	else:
		_on_error(query_result.response_code, query_result.debug_message)


func _on_sku_details_query_completed(sku_details):
	for available_sku in sku_details:
		print(available_sku)


func _on_purchases_updated(purchases):
	for purchase in purchases:
		if purchase.sku == "remove_ads" and purchase.purchase_state == 1:
			_remove_ads()
			# Google refunds purchases that are not acknowledged, see
			# https://developer.android.com/google/play/billing/integrate#process
			if not purchase.is_acknowledged:
				payment.acknowledgePurchase(purchase.purchase_token)


func _remove_ads():
	Global.player_data['is_ad_active'] = true
	Global.save_game()
	Yodo.dismiss_banner_ad()
