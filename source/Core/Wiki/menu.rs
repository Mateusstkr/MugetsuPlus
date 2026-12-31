//! AQW Options > General. Instantiate the game's button symbol on its own timeline.
// Depths outside the SWF u16 range cannot collide with a later timeline placement.
use super::*;

const BUTTON: Depth = u16::MAX as Depth + 1;
const CAPTION: Depth = BUTTON + 1;

pub(crate) fn is_wiki(obj: DisplayObject<'_>) -> bool {
    obj.depth() == BUTTON && obj.name().is_some_and(|s| s == WStr::from_units(b"mugetsuWiki"))
}

pub(crate) fn detach<'gc>(mut menu: MovieClip<'gc>, context: &mut UpdateContext<'gc>) {
    if let Some(button) = menu.child_by_depth(BUTTON).filter(|b| is_wiki(*b)) {
        if let Some(label) = menu.child_by_depth(CAPTION) {
            menu.remove_child(context, label);
        }
        menu.remove_child(context, button);
    }
}

pub(super) fn attach<'gc>(menu: MovieClip<'gc>, context: &mut UpdateContext<'gc>) -> Option<()> {
    if menu.has_child_at_depth(BUTTON) || menu.has_child_at_depth(CAPTION) {
        return None;
    }
    let find = |name: &[u8]| menu.child_by_name(WStr::from_units(name), true);
    let left = [find(b"btnFullscreen")?, find(b"btnCameraTool")?,
                find(b"btnScreen")?, find(b"btnAdvOptions")?];
    let right = [find(b"btnIgnore")?, find(b"btnFriend")?, find(b"btnGuild")?];
    let guild = right[2];
    // The exported label is the static text two timeline depths above each button.
    let caption = |button: DisplayObject<'gc>| menu.child_by_depth(button.depth()+2)?.as_text();
    let labels = [caption(right[0])?, caption(right[1])?, caption(guild)?];
    if !left.iter().chain(right.iter()).all(|b| b.as_avm2_button().is_some() && b.id() == guild.id()) {
        return None;
    }
    let source = labels[2];
    let mut placement = swf::PlaceObject {
        version: 2, action: swf::PlaceObjectAction::Place(guild.id()), depth: 0,
        matrix: None, color_transform: None, ratio: None,
        name: Some(swf::SwfStr::from_utf8_str("mugetsuWiki")),
        clip_depth: None, class_name: None, filters: None, background_color: None,
        blend_mode: None, clip_actions: None, has_image: false, is_bitmap_cached: None,
        is_visible: None, amf_data: None,
    };
    let button = menu.instantiate_child(context, guild.id(), BUTTON, &placement)?;
    placement.action = swf::PlaceObjectAction::Place(source.id());
    placement.name = None;
    let label = menu.instantiate_child(context, source.id(), CAPTION, &placement)?.as_text()?;
    if label.set_menu_caption(context, "Wiki").is_none() {
        detach(menu, context);
        return None;
    }
    let mut matrix = guild.base().matrix();
    matrix.ty = left[3].y();
    button.set_matrix(matrix);
    let mut text_matrix = source.base().matrix();
    text_matrix.ty += left[3].y() - guild.y();
    label.set_matrix(text_matrix);
    label.set_filters(source.filters().to_vec().into_boxed_slice());
    for ((button, label), row) in right.into_iter().zip(labels).zip(left) {
        let dy = row.y() - button.y();
        let mut transform = label.base().matrix();
        transform.ty += dy;
        label.set_matrix(transform);
        let mut transform = button.base().matrix();
        transform.ty = row.y();
        button.set_matrix(transform);
    }
    Some(())
}

