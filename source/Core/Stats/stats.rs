//! AQW Stats Overview. Only localize matching text runs on this panel instance.
use super::*;
use crate::display_object::TDisplayObjectContainer;

impl<'gc> Text<'gc> {
    pub(crate) fn translate_stats(menu: MovieClip<'gc>, context: &mut UpdateContext<'gc>) {
        let groups: &[(i32, i32, &[(&str, &str)])] = &[
            (10, 1208, &[("Core Stats", "Atributos")]),
            (11, 1350, &[
                ("Range", "Faixa de dano"), ("Weapon", "Arma"), ("Class", "Classe"),
                ("Cape", "Capa"), ("Helm", "Elmo"), ("Strength", "Força"),
                ("Intellect", "Inteligência"), ("Dexterity", "Destreza"),
                ("Endurance", "Resistência"), ("Wisdom", "Sabedoria"), ("Luck", "Sorte"),
            ]),
            (12, 1533, &[("Combat Stats", "Combate")]),
            (13, 2220, &[
                ("Attack Power", "Poder de ataque"), ("Spell Power", "Poder mágico"),
                ("Hit Chance", "Chance de acerto"), ("Cooldown Reduction", "Redução de recarga"),
            ]),
            (15, 1672, &[("Modifier Stats", "Modificadores")]),
            (16, 2100, &[
                ("Damage Resistance", "Resistência a dano"), ("Damage Boost", "Bônus de dano"),
                ("Physical Resistance", "Resistência física"), ("Physical Boost", "Bônus físico"),
                ("Magical Resistance", "Resistência mágica"), ("Magical Boost", "Bônus mágico"),
                ("Healing Intake", "Cura recebida"), ("Healing Boost", "Bônus de cura"),
                ("DoT Resistance", "Resistência a DoT"), ("DoT Boost", "Bônus de DoT"),
                ("Mana Consumption", "Consumo de mana"),
            ]),
            (20, 2170, &[
                ("Critical Chance", "Chance de crítico"), ("Critical Multiplier", "Multiplicador crítico"),
                ("Evasion Chance", "Chance de esquiva"), ("Max Health", "Vida máxima"),
            ]),
        ];
        for &(depth, limit, labels) in groups {
            if let Some(text) = menu.child_by_depth(depth).and_then(|c| c.as_text()) {
                let _ = text.localize_rows(context, labels, limit);
            }
        }
    }

    fn localize_rows(self, context: &mut UpdateContext<'gc>, labels: &[(&str, &str)], limit: i32) -> Option<()> {
        let mut shared = (*self.0.shared.get()).clone();
        if shared.text_blocks.len() != labels.len() { return None; }
        let library = context.library.library_for_movie(self.movie())?;
        let mut font_id = None;
        let mut height = None;
        for (line, &(original, title)) in shared.text_blocks.iter_mut().zip(labels) {
            font_id = line.font_id.or(font_id);
            height = line.height.or(height);
            let font = library.get_font(font_id?)?;
            let crate::font::GlyphSource::Memory { code_point_to_glyph, .. } = font.glyph_source() else {
                return None;
            };
            if !line.glyphs.iter().map(|g| Some(g.index as usize))
                .eq(original.encode_utf16().map(|c| code_point_to_glyph.get(&c).copied())) {
                return None;
            }
            let scale = height?.get() as f32 / font.scale();
            let width = |run: &[swf::GlyphEntry]| run.iter().map(|g| g.advance).sum::<i32>();
            let before = width(&line.glyphs);
            line.glyphs = title.encode_utf16().map(|c| {
                let index = *code_point_to_glyph.get(&c)?;
                let advance = (font.get_glyph(index)?.advance().get() as f32 * scale).round() as i32;
                Some(swf::GlyphEntry { index: index as u32, advance })
            }).collect::<Option<Vec<_>>>()?;
            let after = width(&line.glyphs);
            if after > limit {
                line.font_id = font_id;
                line.height = Some(Twips::new(height?.get() * limit / after));
                for glyph in &mut line.glyphs { glyph.advance = glyph.advance * limit / after; }
            } else {
                line.height = height;
                line.font_id = font_id;
            }
            if labels.len() == 1 {
                let shift = (before - width(&line.glyphs)) / 2;
                line.x_offset = Some(line.x_offset.unwrap_or_default() + Twips::new(shift));
            }
        }
        self.set_shared(context, Gc::new(context.gc(), shared));
        Some(())
    }
}
