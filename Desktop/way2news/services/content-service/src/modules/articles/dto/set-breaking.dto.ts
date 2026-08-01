import { IsBoolean } from 'class-validator';

export class SetBreakingDto {
  @IsBoolean()
  breaking!: boolean;
}
