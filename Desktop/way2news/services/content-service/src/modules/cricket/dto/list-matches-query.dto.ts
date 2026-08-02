import { IsIn, IsOptional } from 'class-validator';
import { CricketMatchStatus } from '../cricket.interface';

export class ListMatchesQueryDto {
  @IsOptional()
  @IsIn(['live', 'recent', 'upcoming'])
  status?: CricketMatchStatus;
}
