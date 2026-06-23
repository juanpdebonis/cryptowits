import { PrismaClient } from '../../prisma/generated/client';
import {Injectable, OnModuleInit, OnModuleDestroy} from '@nestjs/common';

@Injectable()
export class PrismaService extends PrismaClient implements OnModuleInit, OnModuleDestroy {

    async onModuleInit(): Promise<void> {
        await this.$connect();
    }

    async onModuleDestroy(): Promise<void>   {
        await this.$disconnect();
    }
}