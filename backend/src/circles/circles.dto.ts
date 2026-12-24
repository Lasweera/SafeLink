import { Transform } from 'class-transformer';
import { ArrayMaxSize, ArrayNotEmpty, ArrayUnique, IsArray, IsIn, IsInt, IsOptional, IsString, IsUUID, Length, Max, Min, ValidateIf } from 'class-validator';

const Trim = () => Transform(({ value }) => (typeof value === 'string' ? value.trim() : value));

export class CreateCircleDto {
  @Trim() @IsString() @Length(1, 40) name: string;
  @Trim() @IsString() @Length(1, 40) displayName: string;
}
export class AcceptDto {
  @Trim() @IsString() @Length(1, 40) displayName: string;
}

export const SCOPES = ['summary', 'selected_answers', 'full'] as const;
export type Scope = (typeof SCOPES)[number];

export class ShareDto {
  @IsUUID() circleId: string;
  @IsArray() @ArrayNotEmpty() @ArrayMaxSize(9) @ArrayUnique() @IsUUID('all', { each: true }) recipientIds: string[];
  @IsIn(SCOPES) scope: Scope;
  @ValidateIf((o) => o.scope === 'selected_answers')
  @IsArray() @ArrayNotEmpty() @ArrayMaxSize(20) @IsString({ each: true })
  questionIds?: string[];
  /** Text the owner chose to add to a message or link check. */
  @IsOptional() @Trim() @IsString() @Length(1, 1000)
  excerpt?: string;
  /** One picture the owner chose and previewed. */
  @IsOptional() @IsUUID()
  attachmentId?: string;
  /** Seven days at most (spec 13.3). */
  @IsInt() @Min(1) @Max(168) expiresInHours: number;
}

export class RespondDto {
  // There is deliberately no "it is safe" answer.
  @IsIn(['stop', 'verify_first', 'comment']) verdict: 'stop' | 'verify_first' | 'comment';
  @Trim() @IsString() @Length(0, 500) message: string;
}
