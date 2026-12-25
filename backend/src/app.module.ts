import { Module } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { ThrottlerGuard, ThrottlerModule } from '@nestjs/throttler';
import { AssessmentsController } from './assessments/assessments.controller';
import { AssessmentsService } from './assessments/assessments.service';
import { AuthModule } from './auth/auth.module';
import { DevicesController } from './devices/devices.controller';
import { CirclesController, InvitationsController } from './circles/circles.controller';
import { CirclesService } from './circles/circles.service';
import { ReviewsController } from './circles/reviews.controller';
import { ReviewsService } from './circles/reviews.service';
import { AccountController, PrivacyController } from './account/account.controller';
import { NotificationsController } from './notifications/notifications.controller';
import { ModerationController, ReportsController } from './reports/reports.controller';
import { RetentionService } from './retention/retention.service';
import { HealthController } from './common/health.controller';
import { ContentController, ProgressController } from './progress/progress.controller';
import { MetricsController } from './admin/metrics.controller';
import { AlertsController, AlertsService } from './circles/alerts';
import { SupportController, SupportDeskController } from './support/support.controller';
import { UploadsController } from './uploads/uploads.controller';
import { UploadsService } from './uploads/uploads.service';
import { Notifier } from './push/notifier';
import { PushController } from './push/push.controller';
import { PushSender } from './push/push-sender';
import { CrashController } from './crash/crash.controller';
import { JobsService } from './jobs/jobs.service';
import { ThreatFeedService } from './threat-feed/threat-feed.service';
import { PrismaModule } from './prisma/prisma.service';
import { ProtocolsController } from './protocols/protocols.controller';
import { ThreatAnalysisController, ThreatAnalysisService } from './threat-analysis/threat-analysis.controller';

@Module({
  imports: [ThrottlerModule.forRoot([{ limit: 120, ttl: 60_000 }]), PrismaModule, AuthModule],
  controllers: [ProtocolsController, AssessmentsController, DevicesController, ThreatAnalysisController, CirclesController, InvitationsController, ReviewsController, AccountController, PrivacyController, NotificationsController, ReportsController, ModerationController, HealthController, ContentController, ProgressController,
    UploadsController, AlertsController, SupportController, SupportDeskController, MetricsController, PushController, CrashController],
  providers: [JobsService, ThreatFeedService, Notifier, PushSender, UploadsService, AlertsService, AssessmentsService, ThreatAnalysisService, CirclesService, ReviewsService, RetentionService, { provide: APP_GUARD, useClass: ThrottlerGuard }],
})
export class AppModule {}
