import { Controller, Get, Query } from '@nestjs/common';
import { toLanguage } from '../common/i18n';
import { protocolsView } from './protocols.view';

@Controller('protocols')
export class ProtocolsController {
  @Get()
  list(@Query('lang') lang?: string) {
    return protocolsView(toLanguage(lang));
  }
}
