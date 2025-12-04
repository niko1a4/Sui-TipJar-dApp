import { useState } from 'react';

interface WithdrawTipsProps {
    balance: string;
    onWithdraw: (amount: string) => Promise<void>;
    onWithdrawAll: () => Promise<void>;
    loading: boolean;
}

function WithdrawTips({ balance, onWithdraw, onWithdrawAll, loading }: WithdrawTipsProps) {
    const [withdrawAmount, setWithdrawAmount] = useState('');
    const [withdrawing, setWithdrawing] = useState(false);

    const balanceInSui = (parseInt(balance) / 1_000_000_000).toFixed(4);

    const handleWithdraw = async (e: React.FormEvent) => {
        e.preventDefault();

        if (!withdrawAmount || parseFloat(withdrawAmount) <= 0) {
            alert('Please enter a valid withdrawal amount');
            return;
        }

        const amountInMist = Math.floor(parseFloat(withdrawAmount) * 1_000_000_000);
        if (amountInMist > parseInt(balance)) {
            alert('Insufficient balance');
            return;
        }

        setWithdrawing(true);
        try {
            await onWithdraw(amountInMist.toString());
            setWithdrawAmount('');
            alert('Withdrawal successful! 💸');
        } catch (error) {
            console.error('Error withdrawing:', error);
            alert('Failed to withdraw. Please try again.');
        } finally {
            setWithdrawing(false);
        }
    };

    const handleWithdrawAll = async () => {
        if (parseInt(balance) === 0) {
            alert('No balance to withdraw');
            return;
        }

        if (!confirm('Are you sure you want to withdraw all tips?')) {
            return;
        }

        setWithdrawing(true);
        try {
            await onWithdrawAll();
            setWithdrawAmount('');
            alert('All tips withdrawn successfully! 💸');
        } catch (error) {
            console.error('Error withdrawing all:', error);
            alert('Failed to withdraw. Please try again.');
        } finally {
            setWithdrawing(false);
        }
    };

    return (
        <div className="action-card">
            <h3>🏦 Withdraw Tips (Owner Only)</h3>
            <p className="gasless-badge">⚡ Gasless transaction</p>
            <p className="balance-info">Available: {balanceInSui} SUI</p>

            <form onSubmit={handleWithdraw}>
                <div className="input-group">
                    <input
                        type="number"
                        step="0.01"
                        min="0"
                        max={balanceInSui}
                        value={withdrawAmount}
                        onChange={(e) => setWithdrawAmount(e.target.value)}
                        placeholder="Amount in SUI"
                        disabled={loading || withdrawing}
                    />
                </div>

                <div className="withdraw-actions">
                    <button type="submit" className="primary-btn" disabled={loading || withdrawing}>
                        {withdrawing ? 'Withdrawing...' : 'Withdraw Amount'}
                    </button>
                    <button
                        type="button"
                        className="secondary-btn"
                        onClick={handleWithdrawAll}
                        disabled={loading || withdrawing}
                    >
                        Withdraw All
                    </button>
                </div>
            </form>
        </div>
    );
}

export default WithdrawTips;