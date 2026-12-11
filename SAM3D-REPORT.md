# SAM 3D Body — try report (11 Dec 2026, ~17:45 PKT)

**Verdict up front:** No mesh obtained in this round, and SAM 3D Body is **not
recommended as a production source for TDM Arena** until Omer decides on two
things: (1) the gated-weights account step, and (2) a license ambiguity that
matters specifically for a shooter game (below). Even if unlocked, expected
gain over the current CC0 hm08 pipeline is **small** — proportions only, no
texture, no clothing/gear, weak face identity. No account created, no payment,
no local GPU/CPU job run, no game assets/scripts touched.

## 1. Verified current state (web, 11 Dec 2026)

- **Repo:** `facebookresearch/sam-3d-body` (public, main @ `b5c765a`), code +
  `demo.py` + `notebook/demo_human.ipynb`. Checkpoints launched 19 Nov 2025;
  paper arXiv:2602.15989.
- **Checkpoints (gated):** `facebook/sam-3d-body-dinov3` (DINOv3-H+, 840M) and
  `facebook/sam-3d-body-vith` (ViT-H, 631M) on Hugging Face. INSTALL.md is
  explicit: *"you need to request access… Once accepted, you need to be
  authenticated to download"*; sanctioned jurisdictions are rejected
  (Pakistan is not comprehensively sanctioned, so access should be grantable).
  Approval may be manual, not instant. Checkpoint download ≈2.1–2.8 GB;
  full pipeline with detector/FOV models ≈6.9 GB per community Colab doc.
- **Input:** single RGB image of a person (detector finds the person;
  optional 2D keypoint/mask prompts, hand refinement). Best on a clear
  full-body photo. Our `reference/` concept/sheet webp images are stylised,
  clothed/geared concept art — usable as input in principle, but the model
  estimates the **body under the clothes**; it does not recover the outfit.
- **Output:** Momentum Human Rig (MHR) parametric mesh — **18,439 vertices,
  127 joints, 70 keypoints**, body + hands + feet, fixed triangle topology,
  pose/shape parameters, camera estimate. **Untextured**: no colour/material,
  no hair, no clothing. Official demo writes visualisations; community
  notebook exports `.obj`/`.glb` + pose JSON. It is a posed body estimate,
  **not a game-ready rig** — skinning weights for our skeleton and retargeting
  to our 50 clips would still be our work.
- **Hardware:** CUDA GPU effectively required (PyTorch + Detectron2 build).
  Weights alone ≈2.8 GB; a free Colab **T4 (16 GB)** is documented as enough
  (first run 15–20 min, mostly Detectron2 build + downloads; then ~10–30 s
  per photo). The 32 GB VRAM figure floating around belongs to the sibling
  **SAM 3D Objects** model, not Body. CPU/GGUF/ONNX community ports exist but
  drop hand refinement and are heavy downloads — not run here (light-memory
  instruction + two sibling jobs running).

## 2. License — exact terms and the shooter problem

SAM License, last updated 19 Nov 2025 (full text read; not Apache/MIT):

- §1.a: non-exclusive, worldwide, **non-transferable, royalty-free** licence to
  use/reproduce/distribute/modify. **No non-commercial clause** — commercial
  use is permitted in principle.
- §1.b.i: redistribution of the materials/derivatives only under the same
  licence with a copy attached (so never bundle weights in the APK).
- §1.b.ii: research publications must acknowledge. §1.b.iv: no reverse
  engineering. §5.a: derivative works you make are yours as between you and
  Meta; §3 disclaims warranty over outputs. Community legal review
  (QtMeshEditor) reads outputs as unrestricted.
- **§1.b.v — the problem clause:** *"You agree not to use, or permit others to
  use, SAM Materials for any activities subject to ITAR or end uses prohibited
  by Trade Controls, including those related to **military or warfare
  purposes**, nuclear industries or applications, espionage, or the
  **development or use of guns or illegal weapons**."*
- §8: Meta may amend terms, effective immediately; continued use = acceptance.

**Honest read for TDM Arena:** the clause is aimed at real weapons/military
end use under trade controls, and a fictional game is almost certainly not
its target — but the words "military or warfare purposes" and "use of guns"
are broad, TDM Arena is literally a military-style shooter, and we would be
using the model *to build its characters*. That is a real ambiguity a
commercial release should not carry when our current pipeline is CC0-clean.
This is not legal advice; it is a flag for Omer's decision. Safest uses if
ever run: internal proportion reference only, final shipped meshes from hm08.

Note: ungated third-party mirrors of the weights exist on HF. Using them to
skip Meta's gated click-through was **not** done and is not recommended —
weights remain under SAM License regardless, and provenance/trust (TorchScript
rig loading) is worse.

## 3. Free routes tried / blockers

| Route | Result |
|---|---|
| Meta official demo (aidemos.meta.com …/convert-body-to-3d) | Linked from repo as free live demo. Text fetch returned **403**; as a subagent I cannot operate the live browser/upload a sheet image, so no mesh. Needs parent/Omer in a real browser; demo also gives no programmatic/batch export. |
| HF Spaces | Community space `akhaliq/sam-3d-body` was returning a Gradio runtime error when checked 10 Jul 2026 (community doc); HF paper page lists **0 Spaces** citing the paper. Hit-or-miss, not reliable. |
| Official weights + Colab T4 | Viable and free, but blocked on **gated HF access** (account + contact details + licence acceptance) — an Omer step per rules. No account created. |
| Paid API (e.g. fal.ai ~$0.02/gen) | Exists per community doc; **not used** — payment needs Omer approval. |
| Local run | Not attempted: heavy download/compute, sibling jobs running, and weights gated anyway. |

## 4. Unlock steps (if Omer approves)

1. Omer (or parent with his go-ahead) creates/uses a Hugging Face account,
   opens `facebook/sam-3d-body-dinov3`, accepts SAM License + shares contact
   details, waits for approval (may be manual).
2. Create HF access token (read-only).
3. In Google Colab (Omer's Google account, free tier): Runtime → T4 GPU;
   open official `notebook/demo_human.ipynb` from the repo (or community
   Colab adaptation); paste token when prompted; upload one full-body sheet
   image per character; run; export mesh `.obj`/`.glb` + pose JSON; download.
   First run ~15–20 min; subsequent photos seconds.
4. Hand meshes to Muse for the comparison in §5. Nothing ships from this
   until the §2 licence question is decided.

## 5. Comparison plan + expected gain vs hm08 (no mesh to compare yet)

If meshes arrive: overlay each against current character (front/side renders,
same height), measure shoulder width, chest/waist/hip, limb lengths, head
ratio vs sheet; check hand/foot plausibility; test shape transfer by fitting
hm08 morphs to SAM proportions (keep hm08 topology, UVs, CC0 skin, existing
rig/clips — SAM mesh itself never replaces our mesh, at most it informs
morph weights). Transfer feasibility is therefore high *as reference*,
low as a drop-in (different topology, no UV/texture story, posed not T-posed).

**Expected gain, honestly:** small. hm08 already gives anatomical topology,
per-character morphs, CC0 skins/eyes, proven on our rig with all clips
(HEAD-MESH-RESEARCH.md, v2.8.0). SAM adds photo-derived proportions — but our
inputs are concept art, not photos of real people, so it would estimate
proportions of a drawing, through clothing/gear it cannot see past, with a
generic face. It solves none of our known gaps (hair shells, skin detail,
identity, clothing/gear, texture). Meshy/Tripo/Rodin-class tools at least
return textured clothed meshes, but their free tiers are limited and
commercial use is ~$20/mo — also an Omer payment decision.

## Recommendation

1. **Do not block character work on SAM 3D Body.** Continue hm08 pipeline.
2. Optional, only if Omer wants the experiment: he does the HF gated-access
   step (§4), we run one character on free Colab T4, compare proportions,
   and use it as reference only — shipped geometry stays CC0 hm08, which
   also keeps the §1.b.v ambiguity out of the product.
3. If a bigger visual jump is wanted, the money question is textured
   image-to-3D (Meshy/Tripo/Rodin ~$20/mo) vs more hm08/hair/skin work —
   Omer's call, not started here.

## Sources

- https://github.com/facebookresearch/sam-3d-body (README + INSTALL.md, read 11 Dec 2026)
- https://scancode-licensedb.aboutcode.org/sam-2025-11-19.html (full SAM License text)
- https://github.com/gantasmo/ares-volumetric/blob/HEAD/docs/sam3d-body-colab.md (Colab T4 steps/timings, HF Space status, fal.ai price — community, verified by its author 10 Jul 2026)
- https://huggingface.co/papers/2602.15989 (0 Spaces citing)
- https://github.com/fernandotonon/qtmesheditor/blob/HEAD/THIRD_PARTY_AI_MODELS.md (independent licence review)
- https://docs.vllm.ai/projects/vllm-omni/en/latest/serving/video_bodies_api/ (gated official repo vs ungated mirror, licence split MHR Apache-2.0)
- Local: `~/workspace/game-tdm/HEAD-MESH-RESEARCH.md`, `PROGRESS.md` (hm08 status)
