# Altcoins FAQ

This page answers some of the common questions about alternative cryptocurrencies - altcoins.

[[toc]]

## Which coins does BTCPay Server support?

Bitcoin is the only focus of the project and its core developers. However, opt in integrations are present for several altcoins:

- BGold (BTG) (also known as Bitcoin Gold)
- Bitcore (BTX)
- Dash (DASH)
- Dogecoin (DOGE)
- Feathercoin (FTC)
- Groestlcoin (GRS)
- Liquid Bitcoin (LBTC) (comes with Liquid Tether support USDt) [(notes on deployment & usage)](https://github.com/btcpayserver/btcpayserver/issues/1282)
- Litecoin (LTC)
- Monacoin (MONA)
- Monero (XMR) [via Plugin](https://plugin-builder.btcpayserver.org/public/plugins/monero-plugin) [(guide on deployment and usage)](https://sethforprivacy.com/guides/accepting-monero-via-btcpay-server/)
- USDt (Tether) on Tron [via plugin](https://plugin-builder.btcpayserver.org/public/plugins/tether-usdt).
- Viacoin (VIA)
- Z-Cash (ZEC) [via plugin](https://plugin-builder.btcpayserver.org/public/plugins/zcash-plugin)

Altcoins are maintained by their respective communities and are listed here only for convenience. For support regarding Altcoin deployment, functionalities or issues, please contact the Altcoin maintainer or community directly.

## Altcoin acceptance via exchange plugins

The following plugins allow you to accept a variety of Altcoins by exchanging them into bitcoin via your store wallet.

- [AllSwap](https://plugin-builder.btcpayserver.org/public/plugins/allswap)
- [Exolix](https://plugin-builder.btcpayserver.org/public/plugins/exolix-plugin)
- [Fixed Float](https://plugin-builder.btcpayserver.org/public/plugins/fixed-float)
- [SideShift](https://plugin-builder.btcpayserver.org/public/plugins/sideshift)
- [Trocador](https://plugin-builder.btcpayserver.org/public/plugins/trocador-app)

Note that these external exchange providers charge your users a fee and can have minimums for transactions.


## Can an XYZ coin be added in BTCPay?

No. BTCPay developers don't add alternative coins on request. Adding a new coin explicitly depends on the community and developers of those coins. Furthermore, BTCPay developers do not spend excessive time testing nor maintaining the altcoins. If you're submitting a PR for a new coin, make sure that it works. If the altcoin integration is not actively maintained it will be removed from BTCPay.

## How to add an altcoin in BTCPay?

To add a new coin to BTCPay, please [follow the instructions here](../Development/Altcoins.md).

## How to add an altcoin to an existing BTCPay deployment?

If you want to expand the number of coins in your existing BTCPay Server installation, make sure that you have enough storage space on your machine.

In this example, we only have Bitcoin, and we're adding Litecoin to our docker deployment.

The coin structure:

```
BTCPAYGEN_CRYPTO1: First supported cryptocurrency (e.g., BTC, LTC. Default: btc)
BTCPAYGEN_CRYPTO2: Second supported crypto currency (e.g. btc, ltc. Default: (empty))
BTCPAYGEN_CRYPTON: N'th supported crypto currency where N is 9 at maximum. (eg. btc, ltc. Default: (empty))
```

To add Litecoin, as your second coin (CRYPTO2) do this :

```bash
sudo su -
export BTCPAYGEN_CRYPTO2="ltc"
. ./btcpay-setup.sh -i
```

## How to remove a coin from BTCPay?

In the [example above](#how-to-add-an-altcoin-to-an-existing-btcpay-deployment) we've added Litecoin as the second coin. To remove a particular coin, use the following command:

```bash
sudo su -
export BTCPAYGEN_CRYPTO2=""
. ./btcpay-setup.sh -i
```

Where CRYPTO**2** should be replaced with a coin number you wish to remove. If you have an XYZ coin as `BTCPAYGEN_CRYPTO3`, and you want to remove it, you should use CRYPTO**3**.
