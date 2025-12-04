import { Injectable, Logger, BadRequestException } from '@nestjs/common';
import { EnokiClient } from '@mysten/enoki';
import { SuiClient } from '@mysten/sui/client';

@Injectable()
export class EnokiService {
    private readonly logger = new Logger(EnokiService.name);
    private enokiClient: EnokiClient;
    private suiClient: SuiClient;

    constructor() {
        this.enokiClient = new EnokiClient({
            apiKey: process.env.ENOKI_SECRET_KEY!,
        });

        this.suiClient = new SuiClient({
            url: process.env.SUI_RPC_URL || 'https://fullnode.testnet.sui.io:443',
        });
    }

    async sponsorTransaction(
        transactionKindBytes: string,
        sender: string,
    ) {
        try {
            this.logger.log(`Sponsoring transaction for sender: ${sender}`);

            const sponsored = await this.enokiClient.createSponsoredTransaction({
                network: 'testnet',
                transactionKindBytes: transactionKindBytes,
                sender,
                allowedMoveCallTargets: [
                    `${process.env.PACKAGE_ID}::contracts::send_tip_sponsored`,
                    `${process.env.PACKAGE_ID}::contracts::withdraw_tips`,
                    `${process.env.PACKAGE_ID}::contracts::withdraw_all`,
                ],
                allowedAddresses: [sender],
            });

            this.logger.log(`Transaction sponsored successfully. Digest: ${sponsored.digest}`);

            return {
                bytes: sponsored.bytes,
                digest: sponsored.digest,
            };
        } catch (error) {
            this.logger.error('Error sponsoring transaction:', error);
            throw new BadRequestException(error.message || 'Failed to sponsor transaction');
        }
    }

    async executeTransaction(digest: string, signature: string) {
        try {
            this.logger.log(`Executing transaction with digest: ${digest}`);

            const result = await this.enokiClient.executeSponsoredTransaction({
                digest,
                signature,
            });

            this.logger.log(`Transaction executed successfully`);

            return result;
        } catch (error) {
            this.logger.error('Error executing transaction:', error);
            throw new BadRequestException(error.message || 'Failed to execute transaction');
        }
    }
}