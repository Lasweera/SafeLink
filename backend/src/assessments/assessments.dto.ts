import { Type } from 'class-transformer';
import { ArrayMaxSize, ArrayNotEmpty, IsArray, IsIn, IsString, Length, ValidateNested, IsUUID } from 'class-validator';
import { ACTIONS, ActionId } from '../protocols/protocols';

export class CreateAssessmentDto {
  @IsIn(ACTIONS) action: ActionId;
}

export class AnswerDto {
  @IsString() @Length(1, 40) questionId: string;
  @IsString() @Length(1, 40) optionId: string;
}

export class SaveAnswersDto {
  @IsArray()
  @ArrayNotEmpty()
  @ArrayMaxSize(20)
  @ValidateNested({ each: true })
  @Type(() => AnswerDto)
  answers: AnswerDto[];
}
export class EvidenceDto {
  @IsUUID() analysisId: string;
}
