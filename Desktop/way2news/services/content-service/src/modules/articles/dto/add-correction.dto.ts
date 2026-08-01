import { IsIn, IsString, MaxLength, MinLength } from 'class-validator';

export class AddCorrectionDto {
  @IsString()
  @MinLength(10)
  @MaxLength(2000)
  summary!: string;

  @IsIn(['factual', 'typo', 'update', 'retraction'])
  correctionType!: 'factual' | 'typo' | 'update' | 'retraction';

  /** Optional updated title. When omitted the title is not changed. */
  @IsString()
  @MinLength(5)
  @MaxLength(500)
  title?: string;

  @IsString()
  excerpt?: string;

  @IsString()
  @MinLength(100)
  content?: string;
}
