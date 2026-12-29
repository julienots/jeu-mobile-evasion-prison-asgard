"""Écrit les .import des tableaux de textures (Texture2DArray, 8 tranches)."""
for k in('d','n','arm'):
    open(f'/home/user/jeu-mobile-evasion-prison-asgard/jeu/assets/tex/ville_{k}.png.import','w').write(f'''[remap]

importer="2d_array_texture"
type="CompressedTexture2DArray"

[deps]

source_file="res://assets/tex/ville_{k}.png"

[params]

compress/mode=2
compress/high_quality=false
compress/lossy_quality=0.7
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
slices/horizontal=1
slices/vertical=8
''')
