#!/usr/bin/env python3
"""构建 iOS 前把 lib/ 里的 Material 图标换成苹果风格的 CupertinoIcons。

只在构建时改工作区文件，仓库里的源码保持和上游一致，合并上游不会因此冲突。
改过的文件记在 .apple_icons_files，restore_build.sh 据此撤销。
表里没有的图标保持原样，运行结束时会列出来。
"""
import pathlib
import re
import sys

# Material 名 -> Cupertino 名；查找时会忽略 _outlined/_rounded/_sharp 后缀
MAP = '''
accessibility_new=person_crop_circle account_box=person_crop_square account_circle=person_crop_circle
add=add add_box=plus_app add_circle_outline=plus_circle add_photo_alternate=photo_on_rectangle
airplane_ticket=ticket album=music_albums alt_route=arrow_branch alternate_email=at
animation=wand_rays apple=device_phone_portrait archive=archivebox arrow_back=back
arrow_downward=arrow_down arrow_forward=chevron_forward arrow_forward_ios=chevron_forward
article=doc_text auto_fix_high=wand_stars autofps_select=speedometer av_timer=timer
bar_chart=chart_bar_fill battery_3_bar=battery_25 beach_access=umbrella block=nosign
bolt=bolt_fill bookmark_add=bookmark border_bottom=rectangle_dock brightness_6=brightness brightness_high=sun_max_fill
brightness_low=sun_min brightness_medium=sun_max bug_report=ant calendar_view_week=calendar
card_giftcard=gift casino=cube cast=tv check=checkmark check_box=checkmark_square_fill
check_box_outline_blank=square check_circle=checkmark_circle_fill
check_circle_outline=checkmark_circle chevron_right=chevron_forward chrome_reader_mode=book
circle=circle_fill cleaning_services=trash_slash clear=xmark clear_all=clear close=xmark
closed_caption=captions_bubble closed_caption_off=captions_bubble code=chevron_left_slash_chevron_right
color_lens=paintbrush comment=chat_bubble_text commit=smallcircle_circle compress=arrow_down_right_arrow_up_left
cookie=circle_grid_hex copy=doc_on_doc copy_all=doc_on_doc_fill dark_mode=moon
data_thresholding=chart_bar_square delete=trash delete_forever=trash_fill delete_outline=trash
design_services=pencil_outline desktop_windows=desktopcomputer devices=device_laptop
done=checkmark done_all=checkmark_alt donut_large=chart_pie download=arrow_down_to_line
download_for_offline=arrow_down_circle drag_indicator=line_horizontal_3
dynamic_feed=rectangle_stack edit=pencil edit_note=square_pencil emoji_emotions=smiley
engineering=wrench enhance_photo_translate=photo equalizer=waveform error=exclamationmark_circle_fill
error_outline=exclamationmark_circle exit_to_app=square_arrow_right expand=arrow_up_down
expand_less=chevron_up expand_more=chevron_down explore=compass extension=cube_box
fast_forward=forward_fill fast_rewind=backward_fill favorite=heart_fill favorite_border=heart
feedback=exclamationmark_bubble file_download=arrow_down_doc file_open=doc file_upload=arrow_up_doc
filter_alt=line_horizontal_3_decrease filter_list=line_horizontal_3_decrease first_page=backward_end
fit_screen=viewfinder flag=flag flash_on=bolt flashlight_on=lightbulb flight_land=airplane
flip=arrow_right_arrow_left folder=folder format_color_fill=drop
format_list_bulleted=list_bullet format_list_numbered_rtl=list_number forward_to_inbox=tray_arrow_up
fullscreen=fullscreen fullscreen_exit=fullscreen_exit functions=function gamepad=gamecontroller
gps_fixed=scope group=person_2 hd=tv headphones=headphones headset=headphones
height=arrow_up_down highlight_off=xmark_circle history=clock home=house horizontal_rule=minus
hourglass_top=hourglass image=photo image_not_supported=photo import_export=arrow_up_arrow_down
indeterminate_check_box=minus_square info=info info_outline=info invert_colors=circle_lefthalf_fill
keyboard=keyboard keyboard_alt=keyboard keyboard_arrow_down=chevron_down
keyboard_arrow_left=chevron_back keyboard_arrow_right=chevron_forward keyboard_arrow_up=chevron_up
keyboard_double_arrow_right=chevron_right_2 label_off=tag last_page=forward_end
linear_scale=slider_horizontal_3 link=link list=list_bullet live_tv=tv
local_fire_department=flame local_parking=car lock_outline=lock login=square_arrow_right
logout=square_arrow_left mail_outline=mail mark_unread_chat_alt=chat_bubble_2 memory=gear_alt
menu=line_horizontal_3 merge=arrow_merge message=chat_bubble mode_comment=chat_bubble
more_horiz=ellipsis more_time=timer more_vert=ellipsis_vertical motion_photos_auto=circle_grid_hex
motion_photos_on=smallcircle_circle motion_photos_pause=pause_circle mouse=hand_point_left
movie_creation=film multitrack_audio=waveform my_location=location_fill music_video=music_note_list
newspaper=news note_alt=square_pencil notifications_active=bell_fill notifications_none=bell
notifications_off=bell_slash offline_bolt=bolt_circle opacity=drop open_in_browser=compass
open_in_full=arrow_up_left_arrow_down_right open_with=move palette=paintbrush
pan_tool_alt=hand_draw password=lock_shield pause=pause_fill pause_circle_outline=pause_circle
pending=ellipsis_circle people=person_2 people_alt=person_2 perm_data_setting=gear_alt person=person
person_add_alt=person_add person_outline=person phone=phone phonelink=device_laptop
photo=photo photo_camera=camera picture_in_picture=rectangle_on_rectangle pin=number
pinch=hand_draw play_arrow=play_arrow_solid play_circle=play_circle_fill
play_circle_outline=play_circle playlist_play=music_note_list post_add=doc_append
preview=eye privacy_tip=shield public=globe push_pin=pin quickreply=bolt_horizontal
radio_button_checked=smallcircle_fill_circle radio_button_off=circle radio_button_unchecked=circle
redeem=gift refresh=arrow_clockwise remove_circle_outline=minus_circle remove_red_eye=eye
repeat=repeat reply=reply rotate_left=rotate_left rotate_right=rotate_right save=floppy_disk
save_alt=square_arrow_down schedule=clock search=search security=shield_lefthalf_fill
send=paperplane settings=settings settings_backup_restore=arrow_counterclockwise share=share
shield=shield shop=bag shopping_bag=bag show_chart=graph_square signal_cellular_alt=antenna_radiowaves_left_right
skip_next=forward_end_fill skip_previous=backward_end_fill smartphone=device_phone_portrait
sms=bubble_left sort=sort_down speaker=speaker_2 speed=speedometer sports_esports=gamecontroller
star=star_fill star_border=star stay_current_landscape=device_phone_landscape storage=tray_2
style=tags subdirectory_arrow_right=arrow_turn_down_right subtitles=captions_bubble
subtitles_off=captions_bubble summarize=doc_text swap_horiz=arrow_right_arrow_left
swap_horizontal_circle=arrow_right_arrow_left_circle swap_vert=arrow_up_arrow_down
switch_account=person_2_square_stack sync=arrow_2_circlepath system_update_alt=arrow_down_to_line
tab=rectangle text_fields=textformat text_format=textformat_alt thumb_up=hand_thumbsup
thumb_up_off_alt=hand_thumbsup timelapse=timelapse timer=timer tips_and_updates=lightbulb
toc=list_bullet_indent touch_app=hand_point_right translate=textformat_abc upcoming=tray_arrow_down
vertical_align_bottom=arrow_down_to_line vertical_align_top=arrow_up_to_line
vibration=waveform_path video_settings=slider_horizontal_below_rectangle view_array=rectangle_split_3x1
view_comfortable=square_grid_3x2 view_timeline=chart_bar_alt_fill visibility=eye
visibility_off=eye_slash volume_down=volume_down volume_off=volume_off volume_up=volume_up
warning=exclamationmark_triangle_fill warning_amber=exclamationmark_triangle watch_later=clock_fill
web_asset=macwindow whatshot=flame widgets=square_grid_2x2 wifi=wifi window=macwindow
zoom_in=zoom_in
'''

TABLE = dict(item.split('=') for item in MAP.split())
ICON = re.compile(r'\bIcons\.([a-z0-9_]+)\b')
IMPORT = "import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;\n"


def lookup(name):
    return TABLE.get(name) or TABLE.get(
        re.sub(r'(_outlined|_rounded|_sharp)+$', '', name))


def main():
    root = pathlib.Path(__file__).resolve().parent.parent
    changed, missing = [], set()
    for path in sorted((root / 'lib').rglob('*.dart')):
        text = path.read_text(encoding='utf-8')
        # part 文件不能写 import，其中的图标保持原样
        if re.search(r'^part of ', text, re.M):
            continue
        # 直接拿字形画图的地方要保留 Material 字体
        if re.search(r'Icons\.\w+\.(codePoint|fontFamily)', text):
            continue

        def repl(match):
            target = lookup(match[1])
            if target is None:
                missing.add(match[1])
                return match[0]
            return f'CupertinoIcons.{target}'

        new = ICON.sub(repl, text)
        if new == text:
            continue
        if IMPORT not in new:
            first = re.search(r'^import ', new, re.M)
            if first is None:
                continue
            new = new[:first.start()] + IMPORT + new[first.start():]
        path.write_text(new, encoding='utf-8')
        changed.append(path.relative_to(root).as_posix())
    (root / '.apple_icons_files').write_text(''.join(f'{p}\n' for p in changed))
    print(f'图标已替换：{len(changed)} 个文件')
    if missing:
        print('保持原样的图标：' + ' '.join(sorted(missing)))


if __name__ == '__main__':
    sys.exit(main())
