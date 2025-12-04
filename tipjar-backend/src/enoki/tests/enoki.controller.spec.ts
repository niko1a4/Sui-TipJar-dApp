import { Test, TestingModule } from '@nestjs/testing';
import { EnokiController } from '../enoki.controller';

describe('EnokiController', () => {
  let controller: EnokiController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [EnokiController],
    }).compile();

    controller = module.get<EnokiController>(EnokiController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
