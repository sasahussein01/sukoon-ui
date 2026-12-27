# sukoon_pay_plus

Apple/Google Pay (`pay`) + RevenueCat (`purchases_flutter`).

## Egypt payments (Paymob / Fawry) recipe
No maintained pub package exists. Correct shape: your server
creates the payment intention/order with secret keys, returns a
checkout URL/token, the app opens it in a WebView (sukoon_plus
webview_flutter), and your server verifies the webhook before
granting anything. Never embed secret keys in the app.
