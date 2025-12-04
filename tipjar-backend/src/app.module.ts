import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { EnokiModule } from './enoki/enoki.module';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
    }),
    EnokiModule,
  ],
})
export class AppModule { }