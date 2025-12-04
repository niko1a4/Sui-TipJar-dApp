import { IsString } from 'class-validator';

export class SponsorTransactionDto {
    @IsString()
    transactionKindBytes: string;

    @IsString()
    sender: string;
}

export class ExecuteTransactionDto {
    @IsString()
    digest: string;

    @IsString()
    signature: string;
}