import { z } from "@hono/zod-openapi";

export const ErrorSchema = z
  .object({ error: z.string(), message: z.string() })
  .openapi("Error");

export const SourceSchema = z
  .object({
    edition: z.string(),
    translator: z.string().nullable(),
    year: z.number().int().nullable(),
    url: z.string(),
    licence: z.string(),
  })
  .openapi("Source");

export const CollectionSchema = z
  .object({
    slug: z.string(),
    title: z.string(),
    line: z.string(),
    position: z.number().int(),
    work_count: z.number().int(),
  })
  .openapi("Collection");

export const WorkSummarySchema = z
  .object({
    slug: z.string(),
    title: z.string(),
    latin_title: z.string().nullable(),
    author: z.string().nullable(),
    position: z.number().int(),
    section_count: z.number().int(),
  })
  .openapi("WorkSummary");

export const SectionSummarySchema = z
  .object({
    number: z.number().int(),
    title: z.string().nullable(),
    passage_count: z.number().int(),
  })
  .openapi("SectionSummary");

export const WorkSchema = z
  .object({
    slug: z.string(),
    collection: z.string(),
    title: z.string(),
    latin_title: z.string().nullable(),
    author: z.string().nullable(),
    source: SourceSchema,
    updated_at: z.string(),
    sections: z.array(SectionSummarySchema),
  })
  .openapi("Work");

export const PassageSchema = z
  .object({
    number: z.number().int(),
    english: z.string(),
    latin: z.string().nullable(),
  })
  .openapi("Passage");

export const SectionSchema = z
  .object({
    work: z.object({ slug: z.string(), title: z.string() }),
    number: z.number().int(),
    title: z.string().nullable(),
    section_count: z.number().int(),
    previous: z.number().int().nullable(),
    next: z.number().int().nullable(),
    passages: z.array(PassageSchema),
  })
  .openapi("Section");

export const SearchResultSchema = z
  .object({
    work: z.string(),
    work_title: z.string(),
    section: z.number().int(),
    number: z.number().int(),
    reference: z.string(),
    english: z.string(),
    snippet: z.string(),
  })
  .openapi("SearchResult");
