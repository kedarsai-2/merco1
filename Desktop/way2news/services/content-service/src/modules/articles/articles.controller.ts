import {
  Body,
  Controller,
  ForbiddenException,
  Get,
  NotFoundException,
  Param,
  Patch,
  Post,
  Query,
  Req,
} from '@nestjs/common';
import { Public } from '../../common/auth/public.decorator';
import { AuthenticatedUser } from '../../common/auth/auth.types';
import { Roles } from '../../common/auth/roles.decorator';
import { ArticlesService } from './articles.service';
import { CreateArticleDto } from './dto/create-article.dto';
import { ListArticlesQueryDto } from './dto/list-articles-query.dto';
import { UpdateArticleDto } from './dto/update-article.dto';
import { ApproveArticleDto } from './dto/approve-article.dto';
import { RejectArticleDto } from './dto/reject-article.dto';
import { RequestChangesDto } from './dto/request-changes.dto';
import { AddCorrectionDto } from './dto/add-correction.dto';
import { SetBreakingDto } from './dto/set-breaking.dto';
import { AssignEditorDto } from './dto/assign-editor.dto';
import { UpdateVerificationDto } from './dto/update-verification.dto';
import { AddSourceLinkDto } from './dto/add-source-link.dto';
import { Delete } from '@nestjs/common';

type Req = { user: AuthenticatedUser };
type PublicReq = { user?: AuthenticatedUser };

function isEditor(user: AuthenticatedUser): boolean {
  return user.roles.some((r) => ['editor', 'admin', 'super_admin'].includes(r));
}

function isAdmin(user: AuthenticatedUser): boolean {
  return user.roles.some((r) => ['admin', 'super_admin'].includes(r));
}

@Controller('articles')
export class ArticlesController {
  constructor(private readonly articlesService: ArticlesService) {}

  // ─── Create ─────────────────────────────────────────────────────────────────

  @Roles('reporter', 'editor', 'admin', 'super_admin', 'user')
  @Post()
  create(@Body() payload: CreateArticleDto, @Req() req: Req) {
    if (!isEditor(req.user)) {
      payload.authorId = req.user.sub;
    }
    return this.articlesService.create(payload);
  }

  // ─── List / read ────────────────────────────────────────────────────────────

  @Public()
  @Get()
  list(@Query() query: ListArticlesQueryDto, @Req() req: PublicReq) {
    if (!req.user) {
      query.status = 'published';
      query.authorId = undefined;
    } else if (
      query.authorId &&
      query.authorId !== req.user.sub &&
      !isEditor(req.user)
    ) {
      throw new ForbiddenException('You can only list your own articles');
    }
    return this.articlesService.list(query, req.user?.sub);
  }

  @Public()
  @Get(':id')
  async findById(
    @Param('id') id: string,
    @Req() req: PublicReq,
    @Query('includeTrust') includeTrust?: string,
    @Query('includeImpact') includeImpact?: string,
  ) {
    const article = req.user && isEditor(req.user)
      ? await this.articlesService.findByIdRaw(id)
      : await this.articlesService.findById(id, req.user?.sub);

    if (!req.user && article.status !== 'published') {
      throw new NotFoundException(`Article ${id} not found`);
    }
    if (
      req.user &&
      !isEditor(req.user) &&
      article.status !== 'published' &&
      article.authorId !== req.user.sub
    ) {
      throw new NotFoundException(`Article ${id} not found`);
    }

    // Embed trust/impact in a single round trip when requested by the client.
    if (includeTrust === 'true') {
      article.trustData = await this.articlesService.getTrustData(id);
    }
    if (includeImpact === 'true') {
      article.localImpacts = await this.articlesService.getLocalImpacts(id);
    }
    return article;
  }

  // ─── Trust Card ─────────────────────────────────────────────────────────────

  @Public()
  @Get(':id/trust')
  getTrust(@Param('id') id: string) {
    return this.articlesService.getTrustData(id);
  }

  @Roles('editor', 'admin', 'super_admin')
  @Patch(':id/verification')
  updateVerification(
    @Param('id') id: string,
    @Body() dto: UpdateVerificationDto,
    @Req() req: Req,
  ) {
    return this.articlesService.updateVerificationState(
      id,
      dto.verificationState,
      req.user.sub,
      req.user.roles,
      dto.reason,
    );
  }

  @Roles('reporter', 'editor', 'admin', 'super_admin', 'user')
  @Post(':id/source-links')
  addSourceLink(@Param('id') id: string, @Body() dto: AddSourceLinkDto, @Req() req: Req) {
    return this.articlesService.addSourceLink(id, dto, req.user.sub, req.user.roles);
  }

  @Roles('reporter', 'editor', 'admin', 'super_admin', 'user')
  @Delete(':id/source-links/:linkId')
  async deleteSourceLink(
    @Param('id') id: string,
    @Param('linkId') linkId: string,
    @Req() req: Req,
  ) {
    await this.articlesService.deleteSourceLink(linkId, id, req.user.sub, req.user.roles);
    return { deleted: true };
  }

  // ─── Reporter: update draft / autosave ──────────────────────────────────────

  @Roles('reporter', 'editor', 'admin', 'super_admin', 'user')
  @Patch(':id')
  async update(
    @Param('id') id: string,
    @Body() payload: UpdateArticleDto,
    @Req() req: Req,
  ) {
    if (!isEditor(req.user)) {
      const article = await this.articlesService.findByIdRaw(id);
      if (article.authorId !== req.user.sub) {
        throw new ForbiddenException('You can only update your own articles');
      }
    }
    return this.articlesService.update(id, payload, req.user.sub, isEditor(req.user));
  }

  // ─── Reporter: submit for review ────────────────────────────────────────────

  @Roles('reporter', 'editor', 'admin', 'super_admin', 'user')
  @Post(':id/submit-review')
  async submitForReview(@Param('id') id: string, @Req() req: Req) {
    const article = await this.articlesService.findByIdRaw(id);
    if (article.authorId !== req.user.sub && !isEditor(req.user)) {
      throw new ForbiddenException('You can only submit your own articles for review');
    }
    return this.articlesService.submitForReview(id, req.user.sub);
  }

  /** Backward-compatible alias */
  @Roles('reporter', 'editor', 'admin', 'super_admin', 'user')
  @Post(':id/submitForReview')
  submitForReviewAlias(@Param('id') id: string, @Req() req: Req) {
    return this.submitForReview(id, req);
  }

  // ─── Editor: approve (publish immediately or schedule) ──────────────────────

  @Roles('editor', 'admin', 'super_admin')
  @Post(':id/approve')
  approve(@Param('id') id: string, @Body() dto: ApproveArticleDto, @Req() req: Req) {
    return this.articlesService.approve(id, dto, req.user.sub);
  }

  // ─── Editor: reject ─────────────────────────────────────────────────────────

  @Roles('editor', 'admin', 'super_admin')
  @Post(':id/reject')
  reject(@Param('id') id: string, @Body() dto: RejectArticleDto, @Req() req: Req) {
    return this.articlesService.reject(id, dto, req.user.sub);
  }

  // ─── Editor: request changes ────────────────────────────────────────────────

  @Roles('editor', 'admin', 'super_admin')
  @Post(':id/request-changes')
  requestChanges(@Param('id') id: string, @Body() dto: RequestChangesDto, @Req() req: Req) {
    return this.articlesService.requestChanges(id, dto, req.user.sub);
  }

  // ─── Editor: direct publish (bypasses approve flow) ─────────────────────────

  @Roles('editor', 'admin', 'super_admin')
  @Post(':id/publish')
  publish(@Param('id') id: string, @Req() req: Req) {
    return this.articlesService.publish(id, req.user.sub);
  }

  // ─── Editor: unpublish ──────────────────────────────────────────────────────

  @Roles('editor', 'admin', 'super_admin')
  @Post(':id/unpublish')
  unpublish(@Param('id') id: string, @Req() req: Req) {
    return this.articlesService.unpublish(id, req.user.sub);
  }

  // ─── Editor: archive ────────────────────────────────────────────────────────

  @Roles('editor', 'admin', 'super_admin')
  @Post(':id/archive')
  archive(@Param('id') id: string, @Req() req: Req) {
    return this.articlesService.archive(id, req.user.sub);
  }

  // ─── Admin: assign editor ───────────────────────────────────────────────────

  @Roles('admin', 'super_admin', 'editor')
  @Patch(':id/assign-editor')
  assignEditor(@Param('id') id: string, @Body() dto: AssignEditorDto, @Req() req: Req) {
    // Editors may only self-assign
    if (!isAdmin(req.user) && dto.editorId !== req.user.sub) {
      throw new ForbiddenException('Editors can only assign themselves');
    }
    return this.articlesService.assignEditor(id, dto, req.user.sub);
  }

  // ─── Editor: breaking-news toggle ───────────────────────────────────────────

  @Roles('editor', 'admin', 'super_admin')
  @Patch(':id/breaking')
  setBreaking(@Param('id') id: string, @Body() dto: SetBreakingDto, @Req() req: Req) {
    return this.articlesService.setBreaking(id, dto, req.user.sub);
  }

  // ─── Related articles ───────────────────────────────────────────────────────

  @Public()
  @Get(':id/related')
  getRelatedArticles(@Param('id') id: string, @Req() req: PublicReq) {
    return this.articlesService.getRelatedArticles(id, req.user?.sub);
  }

  // ─── Editor: corrections ────────────────────────────────────────────────────

  @Roles('editor', 'admin', 'super_admin')
  @Post(':id/corrections')
  addCorrection(@Param('id') id: string, @Body() dto: AddCorrectionDto, @Req() req: Req) {
    return this.articlesService.addCorrection(id, dto, req.user.sub);
  }

  @Roles('editor', 'admin', 'super_admin')
  @Get(':id/corrections')
  getCorrectionHistory(@Param('id') id: string) {
    return this.articlesService.getCorrectionHistory(id);
  }

  // ─── Audit log ──────────────────────────────────────────────────────────────

  @Roles('editor', 'admin', 'super_admin')
  @Get(':id/editorial-log')
  getEditorialLog(@Param('id') id: string) {
    return this.articlesService.getEditorialLog(id);
  }
}
