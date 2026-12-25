# 튀르키예판 낱말 그림 — FLUX.2 klein base 4B + uk LoRA(3090). 있는 그림은 건너뜀. STOP 파일이면 멈춤.
import os, sys, time, json, torch
from PIL import Image
from diffusers import Flux2KleinPipeline
R = r"D:\models\art_local\tr_1225"; SRC = r"D:\models\art_local\regionprod\src"
J = json.load(open(os.path.join(R, sys.argv[1]), encoding="utf-8")); seed = int(sys.argv[2]); OUT = os.path.join(R, "out_s%d" % seed); os.makedirs(OUT, exist_ok=True)
pipe = Flux2KleinPipeline.from_pretrained(r"D:\models\flux2-klein-base-4b", torch_dtype=torch.bfloat16).to("cuda")
pipe.load_lora_weights(r"D:\models\uk_lora\lora_1500.safetensors", adapter_name="a"); pipe.set_adapters(["a"], [1.0])
todo = [j for j in J if not os.path.exists(os.path.join(OUT, j["id"] + ".jpg"))]
# 글 인코더(Qwen3 4B)가 같이 올라가 있으면 3090 메모리가 넘쳐 한 장에 260초 걸린다 → 지시문을 먼저 다 바꾸고 인코더를 내린다
with torch.no_grad():
    emb = {t: pipe.encode_prompt(prompt=t, device="cuda", num_images_per_prompt=1, max_sequence_length=512, text_encoder_out_layers=(9, 18, 27))[0].cpu() for t in {j["prompt"] for j in todo} | {""}}
pipe.text_encoder = None; import gc; gc.collect(); torch.cuda.empty_cache()
print("EMB", len(emb), round(torch.cuda.memory_allocated() / 2**30, 1), "GB", flush=True)
print("DEV", torch.cuda.get_device_name(0), flush=True)
for j in todo:
    if os.path.exists(os.path.join(R, "STOP")): print("STOPPED", flush=True); break
    f = os.path.join(OUT, j["id"] + ".jpg")
    if os.path.exists(f): continue
    try:
        t = time.time(); kw = dict(image=Image.open(os.path.join(SRC, j["src"] + ".jpg")).convert("RGB")) if "src" in j else {}
        im = pipe(prompt_embeds=emb[j["prompt"]].to("cuda"), negative_prompt_embeds=emb[""].to("cuda"), height=1024, width=1024, num_inference_steps=16, guidance_scale=4.0, generator=torch.Generator("cuda").manual_seed(seed * 1000 + j["n"]), **kw).images[0]
        im.save(f, quality=92); print(j["id"], round(time.time() - t, 1), "s", flush=True)
    except Exception as e: print("ERR", j["id"], repr(e)[:200], flush=True)
else: print("ALL_DONE", flush=True)
