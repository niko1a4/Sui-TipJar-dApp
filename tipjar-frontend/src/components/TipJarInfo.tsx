interface TipJarInfoProps {
    balance: string;
    totalTipsReceived: string;
    tipCount: string;
    owner: string;
    currentAccount: string;
}

function TipJarInfo({ balance, totalTipsReceived, tipCount, owner, currentAccount }: TipJarInfoProps) {
    const balanceInSui = (parseInt(balance) / 1_000_000_000).toFixed(4);
    const totalTipsInSui = (parseInt(totalTipsReceived) / 1_000_000_000).toFixed(4);
    const isOwner = currentAccount === owner;

    return (
        <div className="info-card">
            <h2>Tip Jar Info</h2>
            <div className="info-grid">
                <div className="info-item">
                    <span className="info-label">Current Balance:</span>
                    <span className="info-value">{balanceInSui} SUI</span>
                </div>
                <div className="info-item">
                    <span className="info-label">Total Tips Received:</span>
                    <span className="info-value">{totalTipsInSui} SUI</span>
                </div>
                <div className="info-item">
                    <span className="info-label">Number of Tips:</span>
                    <span className="info-value">{tipCount}</span>
                </div>
                <div className="info-item full-width">
                    <span className="info-label">Owner:</span>
                    <span className="info-value small">{owner}</span>
                </div>
                {isOwner && (
                    <div className="owner-badge">
                        ✨ You are the owner
                    </div>
                )}
            </div>
        </div>
    );
}

export default TipJarInfo;