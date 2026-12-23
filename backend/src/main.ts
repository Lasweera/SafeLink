import 'dotenv/config';
import { NestFactory } from '@nestjs/core';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { AppModule } from './app.module';
import { configure } from './setup';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);
  configure(app);
  const development = process.env.NODE_ENV === 'development';
  if (development) {
    const config = new DocumentBuilder().setTitle('SafeLink API').setVersion('1').addBearerAuth().build();
    SwaggerModule.setup('api/docs', app, SwaggerModule.createDocument(app, config));
  }
  // Local development listens on this machine only. TLS is terminated in front of the service elsewhere.
  await app.listen(Number(process.env.PORT ?? 3000), development ? '127.0.0.1' : '0.0.0.0');
}
void bootstrap();
