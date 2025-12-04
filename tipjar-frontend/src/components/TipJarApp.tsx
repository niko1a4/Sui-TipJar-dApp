import { useState, useEffect } from 'react';
import { useCurrentAccount, useSignTransaction, useSignAndExecuteTransaction, ConnectButton, useSuiClient } from '@mysten/dapp-kit';
import { Transaction } from '@mysten/sui/transactions';
import { toB64 } from '@mysten/sui/utils';
import TipJarInfo from './TipJarInfo';
import SendTip from './SentTip';
import WithdrawTips from './WithdrawTips';
import '../styles/TipJarApp.css';

const PACKAGE_ID = import.meta.env.VITE_PACKAGE_ID;
const TIP_JAR_ID = import.meta.env.VITE_TIP_JAR_ID;
const BACKEND_URL = import.meta.env.VITE_BACKEND_URL || 'http://localhost:3001';

interface TipJarData {
    balance: string;
    totalTipsReceived: string;
    tipCount: string;
    owner: string;
}

function TipJarApp() {
    const account = useCurrentAccount();
    const suiClient = useSuiClient();
    const { mutateAsync: signTransaction } = useSignTransaction();
    const { mutateAsync: signAndExecuteTransaction } = useSignAndExecuteTransaction();
    const [tipJarData, setTipJarData] = useState<TipJarData | null>(null);
    const [loading, setLoading] = useState(false);
    const [error, setError] = useState<string | null>(null);

    useEffect(() => {
        fetchTipJarData();
        const interval = setInterval(fetchTipJarData, 5000);
        return () => clearInterval(interval);
    }, []);

    const fetchTipJarData = async () => {
        try {
            const object = await suiClient.getObject({
                id: TIP_JAR_ID,
                options: { showContent: true },
            });

            if (object.data?.content && 'fields' in object.data.content) {
                const fields = object.data.content.fields as any;
                setTipJarData({
                    balance: fields.balance,
                    totalTipsReceived: fields.total_tips_received,
                    tipCount: fields.tip_count,
                    owner: fields.owner,
                });
            }
        } catch (err) {
            console.error('Error fetching tip jar data:', err);
        }
    };


    const executeSponsoredTransaction = async (txb: Transaction) => {
        if (!account) {
            throw new Error('Wallet not connected');
        }

        setLoading(true);
        setError(null);

        try {
            txb.setSender(account.address);

            const transactionKindBytes = await txb.build({
                client: suiClient,
                onlyTransactionKind: true,
            });

            console.log('Sending transaction to backend for sponsorship...');

            const sponsorResponse = await fetch(`${BACKEND_URL}/enoki/sponsor`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({
                    transactionKindBytes: toB64(transactionKindBytes),
                    sender: account.address,
                }),
            });

            if (!sponsorResponse.ok) {
                const errorData = await sponsorResponse.json();
                throw new Error(errorData.message || 'Failed to sponsor transaction');
            }

            const { bytes, digest } = await sponsorResponse.json();
            console.log('Transaction sponsored, digest:', digest);


            const sponsoredTx = Transaction.from(bytes);

            console.log('Signing transaction...');

            const { signature } = await signTransaction({
                transaction: sponsoredTx,
            });

            if (!signature) {
                throw new Error('Failed to sign transaction');
            }

            console.log('Executing sponsored transaction on backend...');

            const executeResponse = await fetch(`${BACKEND_URL}/enoki/execute`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ digest, signature }),
            });

            if (!executeResponse.ok) {
                const errorData = await executeResponse.json();
                throw new Error(errorData.message || 'Failed to execute transaction');
            }

            const result = await executeResponse.json();
            console.log('Sponsored transaction executed successfully:', result);

            setTimeout(() => fetchTipJarData(), 2000);
            return result;
        } catch (err: any) {
            console.error('Transaction error:', err);
            setError(err.message || 'Transaction failed');
            throw err;
        } finally {
            setLoading(false);
        }
    };

    const handleSendTip = async (amount: string) => {
        try {
            const coins = await suiClient.getCoins({
                owner: account!.address,
                coinType: '0x2::sui::SUI',
            });

            if (coins.data.length === 0) {
                throw new Error('No coins available. Please get some testnet SUI first.');
            }
            const paymentCoin = coins.data[0];

            if (BigInt(paymentCoin.balance) < BigInt(amount)) {
                throw new Error(`Insufficient balance in coin. You have ${paymentCoin.balance} MIST but need ${amount} MIST`);
            }

            const txb = new Transaction();

            txb.moveCall({
                target: `${PACKAGE_ID}::contracts::send_tip_sponsored`,
                arguments: [
                    txb.object(TIP_JAR_ID),
                    txb.object(paymentCoin.coinObjectId),
                    txb.pure.u64(amount)
                ],
            });

            await executeSponsoredTransaction(txb);
        } catch (error: any) {
            console.error('Error in handleSendTip:', error);
            throw error;
        }
    };

    const handleWithdraw = async (amount: string) => {
        const txb = new Transaction();

        txb.moveCall({
            target: `${PACKAGE_ID}::contracts::withdraw_tips`,
            arguments: [txb.object(TIP_JAR_ID), txb.pure.u64(amount)],
        });

        await executeSponsoredTransaction(txb);
    };

    const handleWithdrawAll = async () => {
        const txb = new Transaction();

        txb.moveCall({
            target: `${PACKAGE_ID}::contracts::withdraw_all`,
            arguments: [txb.object(TIP_JAR_ID)],
        });

        await executeSponsoredTransaction(txb);
    };

    return (
        <div className="app-container">
            <header className="app-header">
                <h1>💧Tip Jar DApp💧</h1>
                <p className="subtitle">Send and receive tips on Sui blockchain - All transactions gasless!</p>
                <ConnectButton />
            </header>

            {error && (
                <div className="error-message">
                    {error}
                </div>
            )}

            {account ? (
                <main className="main-content">
                    {tipJarData && (
                        <TipJarInfo
                            balance={tipJarData.balance}
                            totalTipsReceived={tipJarData.totalTipsReceived}
                            tipCount={tipJarData.tipCount}
                            owner={tipJarData.owner}
                            currentAccount={account.address}
                        />
                    )}

                    <div className="actions-container">
                        <SendTip onSendTip={handleSendTip} loading={loading} />

                        {tipJarData && account.address === tipJarData.owner && (
                            <WithdrawTips
                                balance={tipJarData.balance}
                                onWithdraw={handleWithdraw}
                                onWithdrawAll={handleWithdrawAll}
                                loading={loading}
                            />
                        )}
                    </div>
                </main>
            ) : (
                <div className="connect-prompt">
                    <p>Please connect your wallet to interact with the Tip Jar</p>
                    <p className="gasless-note">✨ All transactions are gasless - we sponsor your gas fees!</p>
                </div>
            )}
        </div>
    );
}

export default TipJarApp;