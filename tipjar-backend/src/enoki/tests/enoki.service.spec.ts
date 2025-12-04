import { Test, TestingModule } from '@nestjs/testing';
import { EnokiService } from '../enoki.service';

describe('EnokiService', () => {
  let service: EnokiService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [EnokiService],
    }).compile();

    service = module.get<EnokiService>(EnokiService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
