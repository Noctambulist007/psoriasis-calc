import { User } from './user.entity';
import { Patient, Gender } from './patient.entity';
import { Assessment, ASSESSMENT_JSON_COLUMNS } from './assessment.entity';
import { Report } from './report.entity';
import {
  GuestSession,
  Content,
  ScoreImage,
  ComorbidityCriterion,
  Promo,
  BreakingNews,
  DoctorVerificationCode,
  AppVersionConfig,
} from './misc.entities';

export {
  User,
  Patient,
  Gender,
  Assessment,
  ASSESSMENT_JSON_COLUMNS,
  Report,
  GuestSession,
  Content,
  ScoreImage,
  ComorbidityCriterion,
  Promo,
  BreakingNews,
  DoctorVerificationCode,
  AppVersionConfig,
};

export const ALL_ENTITIES = [
  User,
  Patient,
  Assessment,
  Report,
  GuestSession,
  Content,
  ScoreImage,
  ComorbidityCriterion,
  Promo,
  BreakingNews,
  DoctorVerificationCode,
  AppVersionConfig,
];
