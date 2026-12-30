# Creating a PSBT with BTCPay Server and Sparrow wallet

This guide explains how you can create a partially signed bitcoin transaction (PSBT) on BTCPay Server and sign and broadcast it with [Sparrow wallet](https://www.sparrowwallet.com/). We use [BitBox02](https://bitbox.swiss/) hardware wallet in this example, but it will work with any other supported hardware wallet. This can be useful if you have an airgapped setup or persons creating the transaction and signing it are different people.

[[toc]]

## 1. Creating a transaction (on BTCPay Server):

* Log into your BTCPay Server and select the store you want to send from
* Under "Wallets" select "Bitcoin"
* Click on button **[Send]**

### On send screen:

![BTCPay: Create transaction on BTCPay Server](./img/psbt-send-sparrow/btcpay-1-send.png "Create a transaction")

* Enter the destination bitcoin address
* Enter the amount
* Optional: Change fee rate (get the current fee rate on [mempool.space](https://mempool.space) depending on how fast you want the transaction to be confirmed)
* **Important**: click on "Advanced Settings" so it expands and check "**Always include non-witness UTXO if available**" (this is needed so hardware wallets like BitBox02 can sign the transaction)
* Optional: on "Allow fee increase (RBF)", set to "Yes" (this is useful if you select a too low fee you can bump the fee so your transaction is not stuck and get’s confirmed)
* Click **[Sign transaction]** button

### On choosing signing method screen:

![BTCPay: Choose signing method: Partially Signed Bitcoin Transaction](./img/psbt-send-sparrow/btcpay-2-choose-signing-method.png "Select Partially Signed Bitcoin Transaction")

* Select "Partially Signed Bitcoin Transaction"

### On PSBT screen:

![BTCPay: Download the PSBT file](./img/psbt-send-sparrow/btcpay-3-download-psbt.png "PSBT screen overview, download PSBT")

* Open the accordion of  "Export PSBT for signing" click on button **[Download PSBT file]**
* Store the file on hard-drive (you can use it to sign the PSBT yourself, or you can send it to somebody doing the signing on Sparrow wallet, see below); e.g. psbt-export.psbt


## 2. Signing and sending the PSBT (on Sparrow wallet)

* Open your Sparrow wallet app and corresponding wallet holding the data for the xPub used in your store
* Next, import the PSBT file you created on BTCPay Server
* In menu: File -> Open Transaction -> File...
* Select the file you stored (or got sent from accounting) e.g. psbt-export.psbt

### On showing the imported PSBT transaction:

![Sparrow wallet: Load the PSBT file](./img/psbt-send-sparrow/sparrow-1-loaded-psbt-for-signing.png "Loaded PSBT for signing")

* Make sure under headline "Signatures:" the signing wallet matches the wallet you intend to spend from.
* Review the destination address and amount against the intended payment. Check that any change output belongs to the expected wallet and that the total network fee is acceptable.
* Click on **[Finalize Transaction for Signing]**

:::tip Fee check before signing
The fee rate in sat/vB is not the total network fee. For example, an estimated signed transaction size of 220 vB at 7 sat/vB implies a fee of 1,540 satoshis. The actual fee is the sum of input amounts minus the sum of all output amounts, including change; the signed size determines the actual fee rate. The example is not a recommended fee rate or a confirmation-time estimate.

Use the transaction details in your wallet to check the actual fee and outputs before signing. If they differ from what you intended, stop and check the transaction with its creator. Do not upload a PSBT, wallet addresses, extended public keys or private wallet material to a third-party calculator. See [Signing with a wallet supporting PSBT](./Wallet.md#signing-with-a-wallet-supporting-psbt).
:::

### Signing the transaction:

![Sparrow wallet: PSBT loaded, ready for signing](./img/psbt-send-sparrow/sparrow-2-loaded-psbt-sign.png)

* Click on **[Sign]**

### Connect Hardware wallet popup:

![Sparrow wallet: connect to hardware wallet (e.g. in our case BitBox02)](./img/psbt-send-sparrow/sparrow-3-scan-for-hww.png "Connect your hardware wallet")

* Plug-in your hardware wallet (BitBox02 in our case)
* Enter your hardware wallet pin (for BitBox02 it shows on screen open BitBox app but you do not need to, wait until you can enter the pin)
* After BitBox02 unlocked, click **[Scan...]**, your hardware wallet will show up

### Wallet connected successfully:

![Sparrow wallet: hardware wallet successfully connected](./img/psbt-send-sparrow/sparrow-4-unlocked-hww.png "BitBox02 successfully connected")

* Click **[Sign]**
* A summary of the transaction will be shown on the BitBox02 device, you need to confirm it there

### Broadcasting the transaction:

![Sparrow wallet: broadcast the transaction](./img/psbt-send-sparrow/sparrow-5-broadcast-transaction.png "Broadcast the transaction")

* After signing was successful you need to broadcast the transaction to the Bitcoin network
* Click **[Broadcast Transaction]**

:::tip
Alternatively, instead of broadcasting the transaction from Sparrow wallet (e.g. if you have an airgapped setup) you could also copy and paste the signed transaction PSBT from the textbox and upload it to your BTCPay Server and let it broadcast the transaction to the network.
:::

**Congrats, done!**

