import { useState } from 'react';

interface SendTipProps {
    onSendTip: (amount: string) => Promise<void>;
    loading: boolean;
}

function SendTip({ onSendTip, loading }: SendTipProps) {
    const [tipAmount, setTipAmount] = useState('');
    const [sending, setSending] = useState(false);

    const handleSubmit = async (e: React.FormEvent) => {
        e.preventDefault();

        if (!tipAmount || parseFloat(tipAmount) <= 0) {
            alert('Please enter a valid tip amount');
            return;
        }

        setSending(true);
        try {
            const amountInMist = Math.floor(parseFloat(tipAmount) * 1_000_000_000).toString();
            await onSendTip(amountInMist);
            setTipAmount('');
            alert('Tip sent successfully! 🎉');
        } catch (error) {
            console.error('Error sending tip:', error);
            alert('Failed to send tip. Please try again.');
        } finally {
            setSending(false);
        }
    };

    const quickTipAmounts = ['0.1', '0.5', '1', '5'];

    return (
        <div className="action-card">
            <h3>💰 Send a Tip</h3>
            <p className="gasless-badge">⚡ Gasless transaction</p>
            <form onSubmit={handleSubmit}>
                <div className="input-group">
                    <input
                        type="number"
                        step="0.01"
                        min="0"
                        value={tipAmount}
                        onChange={(e) => setTipAmount(e.target.value)}
                        placeholder="Amount in SUI"
                        disabled={loading || sending}
                    />
                </div>

                <div className="quick-tips">
                    <span>Quick amounts:</span>
                    {quickTipAmounts.map((amount) => (
                        <button
                            key={amount}
                            type="button"
                            className="quick-tip-btn"
                            onClick={() => setTipAmount(amount)}
                            disabled={loading || sending}
                        >
                            {amount} SUI
                        </button>
                    ))}
                </div>

                <button type="submit" className="primary-btn" disabled={loading || sending}>
                    {sending ? 'Sending...' : 'Send Tip'}
                </button>
            </form>
        </div>
    );
}

export default SendTip;