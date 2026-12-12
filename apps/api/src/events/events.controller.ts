import { Body, Controller, Get, Param, Post, UseGuards } from '@nestjs/common';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { OptionalJwtGuard } from '../common/guards/optional-jwt.guard';
import { AuthUser } from '../common/types';
import { RegistrationsService } from '../registrations/registrations.service';
import { RegisterDto } from './dto';

@Controller('events')
export class EventsController {
  constructor(private readonly registrations: RegistrationsService) {}

  @Get(':storeSlug/:eventPublicId')
  getPublic(
    @Param('storeSlug') storeSlug: string,
    @Param('eventPublicId') eventPublicId: string,
  ) {
    return this.registrations.getPublicEvent(storeSlug, eventPublicId);
  }

  @Get(':storeSlug/:eventPublicId/participants')
  getPublicParticipants(
    @Param('storeSlug') storeSlug: string,
    @Param('eventPublicId') eventPublicId: string,
  ) {
    return this.registrations.getPublicParticipants(storeSlug, eventPublicId);
  }

  @Post(':storeSlug/:eventPublicId/registrations')
  @UseGuards(OptionalJwtGuard)
  register(
    @Param('storeSlug') storeSlug: string,
    @Param('eventPublicId') eventPublicId: string,
    @Body() dto: RegisterDto,
    @CurrentUser() actor?: AuthUser,
  ) {
    return this.registrations.register(
      { ...dto, storeSlug, eventPublicId },
      actor,
    );
  }
}
