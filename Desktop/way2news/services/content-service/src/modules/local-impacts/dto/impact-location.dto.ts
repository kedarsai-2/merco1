import { IsOptional, IsString, IsUUID, MaxLength } from 'class-validator';

export class ImpactLocationDto {
  @IsOptional()
  @IsUUID()
  stateId?: string;

  @IsOptional()
  @IsUUID()
  districtId?: string;

  @IsOptional()
  @IsUUID()
  mandalId?: string;

  @IsOptional()
  @IsUUID()
  localityId?: string;

  @IsString()
  @MaxLength(200)
  locationLabel!: string;
}
