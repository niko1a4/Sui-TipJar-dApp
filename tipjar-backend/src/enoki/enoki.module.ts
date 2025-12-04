import { Module } from '@nestjs/common';
import { EnokiService } from './enoki.service';
import { EnokiController } from './enoki.controller';

@Module({
  controllers: [EnokiController],
  providers: [EnokiService],
  exports: [EnokiService],
})
export class EnokiModule { }