/** @jsxRuntime automatic */
/** @jsxImportSource @oai/artifact-tool/presentation-jsx */

import fs from "node:fs/promises";
import {
  Presentation,
  PresentationFile,
  row,
  column,
  grid,
  panel,
  text,
  shape,
  rule,
  fill,
  hug,
  fixed,
  wrap,
  fr,
} from "@oai/artifact-tool";

const colors = {
  bg: "#F6F2EA",
  ink: "#10233F",
  muted: "#5F6B7A",
  line: "#D7D0C4",
  navy: "#10233F",
  teal: "#0F8B8D",
  tealSoft: "#DDF4F4",
  coral: "#D96C57",
  coralSoft: "#FBE5DE",
  gold: "#D7A64B",
  white: "#FFFFFF",
};

const fonts = {
  title: "Georgia",
  body: "Segoe UI",
};

const layout = {
  safeX: 88,
  safeY: 72,
  titleGap: 18,
  sectionGap: 34,
  columnGap: 34,
};

const styles = {
  coverEyebrow: {
    fontSize: 18,
    bold: true,
    color: colors.gold,
    typeface: fonts.body,
  },
  coverTitle: {
    fontSize: 72,
    bold: true,
    color: colors.white,
    typeface: fonts.title,
    lineSpacing: 0.96,
  },
  coverSubtitle: {
    fontSize: 27,
    color: "#D4DCE5",
    typeface: fonts.body,
  },
  coverMeta: {
    fontSize: 17,
    color: "#D4DCE5",
    typeface: fonts.body,
  },
  slideEyebrow: {
    fontSize: 16,
    bold: true,
    color: colors.teal,
    typeface: fonts.body,
  },
  slideTitle: {
    fontSize: 46,
    bold: true,
    color: colors.ink,
    typeface: fonts.title,
    lineSpacing: 1.0,
  },
  slideSubtitle: {
    fontSize: 22,
    color: colors.muted,
    typeface: fonts.body,
  },
  body: {
    fontSize: 23,
    color: colors.ink,
    typeface: fonts.body,
  },
  bodyMuted: {
    fontSize: 20,
    color: colors.muted,
    typeface: fonts.body,
  },
  small: {
    fontSize: 16,
    color: colors.muted,
    typeface: fonts.body,
  },
  number: {
    fontSize: 78,
    bold: true,
    color: colors.white,
    typeface: fonts.title,
  },
  numberLabel: {
    fontSize: 22,
    bold: true,
    color: colors.white,
    typeface: fonts.body,
  },
  numberNote: {
    fontSize: 18,
    color: "#E5EEF0",
    typeface: fonts.body,
  },
  cardTitle: {
    fontSize: 24,
    bold: true,
    color: colors.ink,
    typeface: fonts.body,
  },
  cardBody: {
    fontSize: 20,
    color: colors.muted,
    typeface: fonts.body,
  },
  deadlineTitle: {
    fontSize: 28,
    bold: true,
    color: colors.ink,
    typeface: fonts.body,
  },
  deadlineDate: {
    fontSize: 44,
    bold: true,
    color: colors.navy,
    typeface: fonts.title,
  },
  deadlineBody: {
    fontSize: 20,
    color: colors.muted,
    typeface: fonts.body,
  },
};

function titleBlock(eyebrow, title, subtitle) {
  return column(
    {
      name: "title-block",
      width: fill,
      height: hug,
      gap: layout.titleGap,
    },
    [
      text(eyebrow, {
        name: "slide-eyebrow",
        width: fill,
        height: hug,
        style: styles.slideEyebrow,
      }),
      text(title, {
        name: "slide-title",
        width: wrap(1220),
        height: hug,
        style: styles.slideTitle,
      }),
      text(subtitle, {
        name: "slide-subtitle",
        width: wrap(1280),
        height: hug,
        style: styles.slideSubtitle,
      }),
    ],
  );
}

function bullet(textValue, accent = colors.teal) {
  return row(
    {
      name: "bullet-row",
      width: fill,
      height: hug,
      gap: 14,
      align: "start",
    },
    [
      shape({
        name: "bullet-dot",
        geometry: "ellipse",
        width: fixed(12),
        height: fixed(12),
        fill: accent,
      }),
      text(textValue, {
        name: "bullet-text",
        width: fill,
        height: hug,
        style: styles.body,
      }),
    ],
  );
}

function timelineBlock(date, title, bodyText, accent, background) {
  return panel(
    {
      name: title,
      width: fill,
      height: fill,
      fill: background,
      padding: { x: 30, y: 30 },
    },
    column(
      {
        name: `${title}-stack`,
        width: fill,
        height: fill,
        gap: 16,
      },
      [
        shape({
          name: `${title}-rule`,
          width: fixed(80),
          height: fixed(8),
          fill: accent,
        }),
        text(title, {
          name: `${title}-heading`,
          width: fill,
          height: hug,
          style: styles.deadlineTitle,
        }),
        text(date, {
          name: `${title}-date`,
          width: fill,
          height: hug,
          style: styles.deadlineDate,
        }),
        text(bodyText, {
          name: `${title}-body`,
          width: wrap(340),
          height: hug,
          style: styles.deadlineBody,
        }),
      ],
    ),
  );
}

function buildPresentation() {
  const presentation = Presentation.create({
    slideSize: { width: 1920, height: 1080 },
  });

  {
    const slide = presentation.slides.add();
    slide.background.fill = colors.navy;
    slide.compose(
      row(
        {
          name: "cover-root",
          width: fill,
          height: fill,
          padding: { x: layout.safeX, y: layout.safeY },
          gap: 52,
          align: "stretch",
        },
        [
          column(
            {
              name: "cover-copy",
              width: fill,
              height: fill,
              gap: 24,
              justify: "between",
            },
            [
              column(
                { name: "cover-top", width: fill, height: hug, gap: 18 },
                [
                  text("Exploratory Data Analysis", {
                    name: "cover-eyebrow",
                    width: fill,
                    height: hug,
                    style: styles.coverEyebrow,
                  }),
                  text("Learning Activities\n1 and 2", {
                    name: "cover-title",
                    width: wrap(980),
                    height: hug,
                    style: styles.coverTitle,
                  }),
                  text(
                    "What each team must produce for LA 1 and LA 2, how to structure the Quarto report, and how to submit the final PDF correctly.",
                    {
                      name: "cover-subtitle",
                      width: wrap(920),
                      height: hug,
                      style: styles.coverSubtitle,
                    },
                  ),
                ],
              ),
              column(
                { name: "cover-bottom", width: fill, height: hug, gap: 14 },
                [
                  rule({ name: "cover-rule", width: fill, stroke: "#5E708A", weight: 2 }),
                  text("Course Code: 22ISE644 | Academic Year: 2025-26 | 6th Semester", {
                    name: "cover-meta",
                    width: fill,
                    height: hug,
                    style: styles.coverMeta,
                  }),
                ],
              ),
            ],
          ),
          panel(
            {
              name: "cover-facts",
              width: fixed(400),
              height: fill,
              fill: "#173A59",
              padding: { x: 30, y: 30 },
            },
            column(
              { name: "cover-facts-stack", width: fill, height: fill, gap: 24 },
              [
                shape({ name: "cover-accent", width: fixed(84), height: fixed(10), fill: colors.gold }),
                text("Two deadlines", {
                  name: "cover-fact-title",
                  width: fill,
                  height: hug,
                  style: { ...styles.cardTitle, color: colors.white, fontSize: 28 },
                }),
                column(
                  { name: "cover-fact-1", width: fill, height: hug, gap: 8 },
                  [
                    text("LA 1", {
                      name: "cover-fact-1-title",
                      width: fill,
                      height: hug,
                      style: { ...styles.numberLabel, fontSize: 24 },
                    }),
                    text("5 April 2026", {
                      name: "cover-fact-1-date",
                      width: fill,
                      height: hug,
                      style: { ...styles.number, fontSize: 42 },
                    }),
                  ],
                ),
                rule({ name: "cover-fact-rule", width: fill, stroke: "#5E708A", weight: 2 }),
                column(
                  { name: "cover-fact-2", width: fill, height: hug, gap: 8 },
                  [
                    text("LA 2", {
                      name: "cover-fact-2-title",
                      width: fill,
                      height: hug,
                      style: { ...styles.numberLabel, fontSize: 24 },
                    }),
                    text("12 April 2026", {
                      name: "cover-fact-2-date",
                      width: fill,
                      height: hug,
                      style: { ...styles.number, fontSize: 42 },
                    }),
                  ],
                ),
                text("Both activities must be combined into one consolidated PDF for Moodle submission.", {
                  name: "cover-fact-note",
                  width: fill,
                  height: hug,
                  style: styles.numberNote,
                }),
              ],
            ),
          ),
        ],
      ),
      { frame: { left: 0, top: 0, width: 1920, height: 1080 }, baseUnit: 8 },
    );
  }

  {
    const slide = presentation.slides.add();
    slide.background.fill = colors.bg;
    slide.compose(
      column(
        {
          name: "la1-root",
          width: fill,
          height: fill,
          padding: { x: layout.safeX, y: layout.safeY },
          gap: layout.sectionGap,
        },
        [
          titleBlock(
            "Learning Activity 1",
            "Build a comprehensive EDA report in Quarto",
            "The output is a team report based on the assigned dataset in the official sheet.",
          ),
          row(
            {
              name: "la1-body",
              width: fill,
              height: fill,
              gap: layout.columnGap,
              align: "stretch",
            },
            [
              panel(
                {
                  name: "la1-number-panel",
                  width: fixed(400),
                  height: fill,
                  fill: colors.teal,
                  padding: { x: 30, y: 30 },
                },
                column(
                  { name: "la1-number-stack", width: fill, height: fill, gap: 16 },
                  [
                    shape({ name: "la1-number-rule", width: fixed(84), height: fixed(10), fill: colors.gold }),
                    text("50+", {
                      name: "la1-number",
                      width: fill,
                      height: hug,
                      style: styles.number,
                    }),
                    text("R commands / functions", {
                      name: "la1-number-label",
                      width: fill,
                      height: hug,
                      style: styles.numberLabel,
                    }),
                    text("The report should demonstrate depth, not just a checklist of screenshots.", {
                      name: "la1-number-note",
                      width: fill,
                      height: hug,
                      style: styles.numberNote,
                    }),
                  ],
                ),
              ),
              column(
                { name: "la1-details", width: fill, height: fill, gap: 22 },
                [
                  bullet("Use R Quarto (.qmd) inside RStudio to conduct the exploratory analysis."),
                  bullet("Work only with the dataset assigned to your team number from the official sheet."),
                  bullet("Mention Team Number, Team Name, all members, USNs, and Section on the first page."),
                  bullet("Compile the QMD source and the rendered output into one single PDF."),
                  bullet("Submit the final consolidated PDF to the EDA section of Moodle by 5 April 2026, 11:59 PM."),
                ],
              ),
            ],
          ),
          text("Marked as a hard deadline. Late submissions will not be accepted.", {
            name: "la1-footer",
            width: fill,
            height: hug,
            style: styles.small,
          }),
        ],
      ),
      { frame: { left: 0, top: 0, width: 1920, height: 1080 }, baseUnit: 8 },
    );
  }

  {
    const slide = presentation.slides.add();
    slide.background.fill = colors.bg;
    slide.compose(
      column(
        {
          name: "la1-workflow-root",
          width: fill,
          height: fill,
          padding: { x: layout.safeX, y: layout.safeY },
          gap: layout.sectionGap,
        },
        [
          titleBlock(
            "LA 1 workflow",
            "How to structure the report before you write the analysis",
            "Keep the report readable: collect the evidence first, then write the interpretation around it.",
          ),
          grid(
            {
              name: "la1-workflow-grid",
              width: fill,
              height: fill,
              columns: [fr(1), fr(1), fr(1)],
              columnGap: 28,
              alignItems: "start",
            },
            [
              column(
                { name: "la1-step-1", width: fill, height: hug, gap: 14 },
                [
                  shape({ name: "la1-step-1-mark", width: fixed(74), height: fixed(8), fill: colors.teal }),
                  text("1. Confirm the dataset", {
                    name: "la1-step-1-title",
                    width: fill,
                    height: hug,
                    style: styles.cardTitle,
                  }),
                  bullet("Use only the dataset linked to your team number."),
                  bullet("Add the first-page team metadata exactly as required."),
                ],
              ),
              column(
                { name: "la1-step-2", width: fill, height: hug, gap: 14 },
                [
                  shape({ name: "la1-step-2-mark", width: fixed(74), height: fixed(8), fill: colors.coral }),
                  text("2. Build the EDA", {
                    name: "la1-step-2-title",
                    width: fill,
                    height: hug,
                    style: styles.cardTitle,
                  }),
                  bullet("Use at least 50 R commands or functions from the module topics."),
                  bullet("Add summaries, checks, and visuals that explain the data clearly."),
                ],
              ),
              column(
                { name: "la1-step-3", width: fill, height: hug, gap: 14 },
                [
                  shape({ name: "la1-step-3-mark", width: fixed(74), height: fixed(8), fill: colors.gold }),
                  text("3. Export cleanly", {
                    name: "la1-step-3-title",
                    width: fill,
                    height: hug,
                    style: styles.cardTitle,
                  }),
                  bullet("Render the .qmd report and combine the source code with the output in one PDF."),
                  bullet("Check readability before upload so the final file looks polished at full size."),
                ],
              ),
            ],
          ),
          rule({ name: "la1-workflow-rule", width: fill, stroke: colors.line, weight: 2 }),
          text("Submission target: EDA section of Moodle | Deadline: 5 April 2026, 11:59 PM", {
            name: "la1-workflow-footer",
            width: fill,
            height: hug,
            style: styles.small,
          }),
        ],
      ),
      { frame: { left: 0, top: 0, width: 1920, height: 1080 }, baseUnit: 8 },
    );
  }

  {
    const slide = presentation.slides.add();
    slide.background.fill = colors.bg;
    slide.compose(
      column(
        {
          name: "la2-root",
          width: fill,
          height: fill,
          padding: { x: layout.safeX, y: layout.safeY },
          gap: layout.sectionGap,
        },
        [
          titleBlock(
            "Learning Activity 2",
            "Advanced data visualization with the same assigned dataset",
            "This activity focuses on Module 5 and expects a broad, varied visualization set built in Quarto.",
          ),
          row(
            {
              name: "la2-body",
              width: fill,
              height: fill,
              gap: layout.columnGap,
              align: "stretch",
            },
            [
              panel(
                {
                  name: "la2-number-panel",
                  width: fixed(400),
                  height: fill,
                  fill: colors.coral,
                  padding: { x: 30, y: 30 },
                },
                column(
                  { name: "la2-number-stack", width: fill, height: fill, gap: 16 },
                  [
                    shape({ name: "la2-number-rule", width: fixed(84), height: fixed(10), fill: colors.gold }),
                    text("30+", {
                      name: "la2-number",
                      width: fill,
                      height: hug,
                      style: styles.number,
                    }),
                    text("visualizations", {
                      name: "la2-number-label",
                      width: fill,
                      height: hug,
                      style: styles.numberLabel,
                    }),
                    text("Plots, charts, and graphs should show variety and support interpretation.", {
                      name: "la2-number-note",
                      width: fill,
                      height: hug,
                      style: styles.numberNote,
                    }),
                  ],
                ),
              ),
              column(
                { name: "la2-details", width: fill, height: fill, gap: 22 },
                [
                  bullet("Use the same Team Number and assigned dataset listed in the official sheet."),
                  bullet("Use R Quarto in RStudio and base the report on Module 5: Data Visualization."),
                  bullet("Generate the report in HTML or Word first, then export or save it as PDF."),
                  bullet("Place the Team Number, Team Name, members, USNs, and Section on the first page."),
                  bullet("Ensure the final PDF combines the QMD source code and the compiled output together."),
                ],
              ),
            ],
          ),
          text("Hard deadline: 12 April 2026, 11:59 PM | Upload to the LA 2 section of Moodle.", {
            name: "la2-footer",
            width: fill,
            height: hug,
            style: styles.small,
          }),
        ],
      ),
      { frame: { left: 0, top: 0, width: 1920, height: 1080 }, baseUnit: 8 },
    );
  }

  {
    const slide = presentation.slides.add();
    slide.background.fill = colors.bg;
    slide.compose(
      column(
        {
          name: "la2-viz-root",
          width: fill,
          height: fill,
          padding: { x: layout.safeX, y: layout.safeY },
          gap: layout.sectionGap,
        },
        [
          titleBlock(
            "LA 2 visualization focus",
            "A simple way to reach 30 distinct visualizations without repeating yourself",
            "Aim for variety across comparison, distribution, relationship, and composition views.",
          ),
          grid(
            {
              name: "la2-viz-grid",
              width: fill,
              height: fill,
              columns: [fr(1), fr(1), fr(1), fr(1)],
              columnGap: 24,
              alignItems: "start",
            },
            [
              column(
                { name: "viz-family-1", width: fill, height: hug, gap: 12 },
                [
                  shape({ name: "viz-family-1-mark", width: fixed(74), height: fixed(8), fill: colors.teal }),
                  text("Compare", {
                    name: "viz-family-1-title",
                    width: fill,
                    height: hug,
                    style: styles.cardTitle,
                  }),
                  text("Bar charts, grouped bars, and category ranking views.", {
                    name: "viz-family-1-body",
                    width: fill,
                    height: hug,
                    style: styles.cardBody,
                  }),
                ],
              ),
              column(
                { name: "viz-family-2", width: fill, height: hug, gap: 12 },
                [
                  shape({ name: "viz-family-2-mark", width: fixed(74), height: fixed(8), fill: colors.coral }),
                  text("Distribute", {
                    name: "viz-family-2-title",
                    width: fill,
                    height: hug,
                    style: styles.cardTitle,
                  }),
                  text("Histograms, density plots, box plots, and violin plots.", {
                    name: "viz-family-2-body",
                    width: fill,
                    height: hug,
                    style: styles.cardBody,
                  }),
                ],
              ),
              column(
                { name: "viz-family-3", width: fill, height: hug, gap: 12 },
                [
                  shape({ name: "viz-family-3-mark", width: fixed(74), height: fixed(8), fill: colors.gold }),
                  text("Relate", {
                    name: "viz-family-3-title",
                    width: fill,
                    height: hug,
                    style: styles.cardTitle,
                  }),
                  text("Scatter plots, correlation views, pairwise plots, and heatmaps.", {
                    name: "viz-family-3-body",
                    width: fill,
                    height: hug,
                    style: styles.cardBody,
                  }),
                ],
              ),
              column(
                { name: "viz-family-4", width: fill, height: hug, gap: 12 },
                [
                  shape({ name: "viz-family-4-mark", width: fixed(74), height: fixed(8), fill: colors.navy }),
                  text("Compose", {
                    name: "viz-family-4-title",
                    width: fill,
                    height: hug,
                    style: styles.cardTitle,
                  }),
                  text("Stacked charts, proportions, and summary dashboards when they help the story.", {
                    name: "viz-family-4-body",
                    width: fill,
                    height: hug,
                    style: styles.cardBody,
                  }),
                ],
              ),
            ],
          ),
          rule({ name: "la2-viz-rule", width: fill, stroke: colors.line, weight: 2 }),
          text("The goal is not 30 copies of the same plot. The goal is deliberate variety with a clear explanation under each figure.", {
            name: "la2-viz-footer",
            width: fill,
            height: hug,
            style: styles.small,
          }),
        ],
      ),
      { frame: { left: 0, top: 0, width: 1920, height: 1080 }, baseUnit: 8 },
    );
  }

  {
    const slide = presentation.slides.add();
    slide.background.fill = colors.bg;
    slide.compose(
      column(
        {
          name: "summary-root",
          width: fill,
          height: fill,
          padding: { x: layout.safeX, y: layout.safeY },
          gap: layout.sectionGap,
        },
        [
          titleBlock(
            "Final submission checklist",
            "Keep the two activities aligned so the upload is complete on the first attempt",
            "Use the same team information on both reports and make the combined PDF easy to review.",
          ),
          row(
            {
              name: "summary-blocks",
              width: fill,
              height: fill,
              gap: layout.columnGap,
              align: "stretch",
            },
            [
              timelineBlock(
                "5 April 2026",
                "LA 1",
                "EDA report in Quarto, 50+ R functions, and one consolidated PDF.",
                colors.teal,
                colors.tealSoft,
              ),
              timelineBlock(
                "12 April 2026",
                "LA 2",
                "Advanced visualization report with 30+ plots, charts, or graphs.",
                colors.coral,
                colors.coralSoft,
              ),
            ],
          ),
          column(
            { name: "summary-reminders", width: fill, height: hug, gap: 14 },
            [
              bullet("Check that the first page includes Team Number, Team Name, all members, USNs, and Section."),
              bullet("Export the QMD source and the compiled output together in one PDF file."),
              bullet("Upload only to the correct Moodle section before the hard deadline.", colors.gold),
            ],
          ),
        ],
      ),
      { frame: { left: 0, top: 0, width: 1920, height: 1080 }, baseUnit: 8 },
    );
  }

  return presentation;
}

const presentation = buildPresentation();
const pptxBlob = await PresentationFile.exportPptx(presentation);
await pptxBlob.save("output/output.pptx");

const previewDir = new URL("../scratch/previews/", import.meta.url);
await fs.mkdir(previewDir, { recursive: true });
const slideTotal = presentation.slides.count ?? presentation.slides.length ?? 0;
for (let index = 0; index < slideTotal; index += 1) {
  const slide = presentation.slides.getItem(index);
  const png = await slide.export({ format: "png" });
  const pngPath = new URL(`slide-${String(index + 1).padStart(2, "0")}.png`, previewDir);
  await fs.writeFile(pngPath, Buffer.from(await png.arrayBuffer()));
}

const inspectPath = new URL("../scratch/inspect.ndjson", import.meta.url);
const inspectText = await presentation.inspect({ kind: "slide,textbox,shape,layout" });
await fs.writeFile(inspectPath, JSON.stringify(inspectText, null, 2), "utf8");
