export type UserRecord = {
  id: string;
  email: string;
  name: string;
  interests: string[];
  preferredLanguages: string[];
  district: string | null;
  state: string | null;
  roles: string[];
  createdAt: string;
  updatedAt: string;
};

export type CreateUserPayload = {
  email: string;
  name: string;
  interests?: string[];
  preferredLanguages?: string[];
  district?: string;
  state?: string;
};
