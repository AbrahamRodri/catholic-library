import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { WebStandardStreamableHTTPServerTransport } from "@modelcontextprotocol/sdk/server/webStandardStreamableHttp.js";
import { z } from "zod";
import {
  ContentError,
  CreateWorkInput,
  createWork,
  listChanges,
  listCollections,
  listWorks,
  readSection,
  setPublished,
  UpdatePassageInput,
  UploadSectionsInput,
  updatePassage,
  uploadSections,
} from "./content";

const RULES = `Catholic Library content. Every text must be public domain and copied verbatim from the source
you name: never write, paraphrase, modernise or fill in a text from memory. If you cannot see the
source text, stop and say so. Use Douay-Rheims names and numbering for Scripture. A new work stays
hidden until publish_work.`;

type Result = { content: { type: "text"; text: string }[]; isError?: boolean };

async function run(fn: () => Promise<unknown>): Promise<Result> {
  try {
    return { content: [{ type: "text", text: JSON.stringify(await fn(), null, 2) }] };
  } catch (e) {
    if (e instanceof ContentError || e instanceof z.ZodError) {
      return { content: [{ type: "text", text: e.message }], isError: true };
    }
    throw e;
  }
}

export function buildServer(db: D1Database, actor: string) {
  const server = new McpServer({ name: "catholic-library", version: "1.0.0" }, { instructions: RULES });
  const readOnly = { readOnlyHint: true, destructiveHint: false };

  server.registerTool(
    "list_collections",
    { description: "The eight shelves of the Library, with how many works each holds.", annotations: readOnly },
    () => run(() => listCollections(db)),
  );
  server.registerTool(
    "list_works",
    {
      description: "Works in the library, published or not. Filter by collection slug.",
      inputSchema: { collection: z.string().optional() },
      annotations: readOnly,
    },
    ({ collection }) => run(() => listWorks(db, collection)),
  );
  server.registerTool(
    "read_section",
    {
      description: "Read one section (chapter, article) of a work, published or not.",
      inputSchema: { work: z.string(), number: z.number().int().positive() },
      annotations: readOnly,
    },
    ({ work, number }) => run(() => readSection(db, work, number)),
  );
  server.registerTool(
    "list_changes",
    {
      description: "The most recent content changes: who, when, what.",
      inputSchema: { limit: z.number().int().min(1).max(100).optional() },
      annotations: readOnly,
    },
    ({ limit }) => run(() => listChanges(db, limit)),
  );
  server.registerTool(
    "create_work",
    {
      description: "Add a new work, hidden until published. A source (edition, URL, licence) is required.",
      inputSchema: CreateWorkInput.shape,
      annotations: { destructiveHint: false },
    },
    (input) => run(() => createWork(db, actor, CreateWorkInput.parse(input))),
  );
  server.registerTool(
    "upload_sections",
    {
      description:
        "Add or replace sections of a work with their passages, verbatim from the source. A section number that already exists is replaced whole. At most 50 sections and 2000 passages per call.",
      inputSchema: UploadSectionsInput.shape,
      annotations: { destructiveHint: true },
    },
    (input) => run(() => uploadSections(db, actor, UploadSectionsInput.parse(input))),
  );
  server.registerTool(
    "update_passage",
    {
      description: "Correct one passage. Say why and which printed edition you checked it against.",
      inputSchema: UpdatePassageInput.shape,
      annotations: { destructiveHint: true },
    },
    (input) => run(() => updatePassage(db, actor, UpdatePassageInput.parse(input))),
  );
  server.registerTool(
    "publish_work",
    { description: "Show a work in the apps.", inputSchema: { work: z.string() }, annotations: { destructiveHint: false } },
    ({ work }) => run(() => setPublished(db, actor, work, true)),
  );
  server.registerTool(
    "unpublish_work",
    { description: "Hide a work from the apps again.", inputSchema: { work: z.string() }, annotations: { destructiveHint: false } },
    ({ work }) => run(() => setPublished(db, actor, work, false)),
  );
  return server;
}

// One stateless MCP exchange per request.
export async function handleMcp(request: Request, db: D1Database, actor: string): Promise<Response> {
  const server = buildServer(db, actor);
  const transport = new WebStandardStreamableHTTPServerTransport({ sessionIdGenerator: undefined, enableJsonResponse: true });
  await server.connect(transport);
  return transport.handleRequest(request);
}
