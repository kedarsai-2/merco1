import { IsUUID } from 'class-validator';

export class ListMandalsQueryDto {
  @IsUUID()
  districtId!: string;
}
