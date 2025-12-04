import { Controller, Post, Body } from '@nestjs/common';
import { EnokiService } from './enoki.service';
import { SponsorTransactionDto, ExecuteTransactionDto } from './dto/sponsor-transaction.dto';

@Controller('enoki')
export class EnokiController {
    constructor(private readonly enokiService: EnokiService) { }

    @Post('sponsor')
    async sponsorTransaction(@Body() dto: SponsorTransactionDto) {
        return this.enokiService.sponsorTransaction(
            dto.transactionKindBytes,
            dto.sender,
        );
    }

    @Post('execute')
    async executeTransaction(@Body() dto: ExecuteTransactionDto) {
        return this.enokiService.executeTransaction(dto.digest, dto.signature);
    }
}