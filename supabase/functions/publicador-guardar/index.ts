// Función del servidor del Publicador.
// - accion "verificar": comprueba el código de Modificar.
// - accion "guardar": comprueba el código, sube las fotos nuevas, borra las que ya no se usan
//   y guarda la publicación para que todos la vean.
// Se llama con FormData: campo "datos" (JSON) y las fotos nuevas como archivos.
import { createClient } from "npm:@supabase/supabase-js@2.45.4";

const BUCKET = "publicador-fotos";
const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const resp = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...CORS, "Content-Type": "application/json" } });

async function sha256(txt: string) {
  const b = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(txt));
  return [...new Uint8Array(b)].map((x) => x.toString(16).padStart(2, "0")).join("");
}

const sb = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
  auth: { persistSession: false },
});

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: CORS });
  if (req.method !== "POST") return resp({ error: "Método no permitido" }, 405);

  try {
    const form = await req.formData();
    const datos = JSON.parse(String(form.get("datos") || "{}"));
    const codigo = String(datos.codigo || "");

    // Comprobar el código
    const { data: sec, error: e1 } = await sb.from("publicador_secreto").select("codigo_hash").eq("id", 1).single();
    if (e1 || !sec) return resp({ error: "No se pudo comprobar el código" }, 500);
    if (!codigo || (await sha256(codigo)) !== sec.codigo_hash) {
      await new Promise((r) => setTimeout(r, 800)); // frena intentos repetidos
      return resp({ error: "Código incorrecto" }, 401);
    }
    if (datos.accion === "verificar") return resp({ ok: true });
    if (datos.accion !== "guardar") return resp({ error: "Acción desconocida" }, 400);

    // Grupos
    const grupos = (Array.isArray(datos.grupos) ? datos.grupos : [])
      .filter((g: any) => g && typeof g.url === "string" && /^https:\/\/www\.facebook\.com\/groups\//.test(g.url))
      .map((g: any) => ({ id: String(g.id), url: g.url, nombre: String(g.nombre || "Grupo").slice(0, 200) }));

    // Fotos: cada entrada es { url } (ya subida) o { archivo: "nombreCampo" } (nueva)
    const base = `${Deno.env.get("SUPABASE_URL")}/storage/v1/object/public/${BUCKET}/`;
    const fotos: string[] = [];
    for (const f of (Array.isArray(datos.fotos) ? datos.fotos : []).slice(0, 10)) {
      if (f?.url && String(f.url).startsWith(base)) { fotos.push(f.url); continue; }
      const archivo = f?.archivo ? form.get(f.archivo) : null;
      if (!(archivo instanceof File)) continue;
      if (!archivo.type.startsWith("image/") || archivo.size > 8_000_000) return resp({ error: "Foto no válida" }, 400);
      const ext = archivo.type.includes("png") ? "png" : "jpg";
      const ruta = `${Date.now().toString(36)}-${crypto.randomUUID().slice(0, 8)}.${ext}`;
      const { error } = await sb.storage.from(BUCKET).upload(ruta, archivo, { contentType: archivo.type });
      if (error) return resp({ error: "No se pudo subir una foto" }, 500);
      fotos.push(base + ruta);
    }

    // Guardar
    const fila = {
      id: 1,
      texto: String(datos.texto || ""),
      fotos,
      grupos,
      version: Date.now().toString(36),
      updated_at: new Date().toISOString(),
    };
    const { data: antes } = await sb.from("publicador_contenido").select("fotos").eq("id", 1).single();
    const { error: e2 } = await sb.from("publicador_contenido").upsert(fila);
    if (e2) return resp({ error: "No se pudo guardar" }, 500);

    const nuevoCodigo = String(datos.nuevoCodigo || "").trim();
    if (nuevoCodigo) await sb.from("publicador_secreto").update({ codigo_hash: await sha256(nuevoCodigo) }).eq("id", 1);

    // Borrar fotos que ya no se usan
    const sobran = ((antes?.fotos as string[]) || []).filter((u) => !fotos.includes(u) && u.startsWith(base))
      .map((u) => u.slice(base.length));
    if (sobran.length) await sb.storage.from(BUCKET).remove(sobran);

    return resp({ ok: true, contenido: fila });
  } catch (e) {
    return resp({ error: "Error inesperado" }, 500);
  }
});
