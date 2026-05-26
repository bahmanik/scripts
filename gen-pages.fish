#!/usr/bin/env fish

for file in **/page.tsx
    # Skip if file has more than 0 bytes
    if test (wc -c < $file) -gt 0
        continue
    end

    # Get parent directory name
    set segment (basename (dirname $file))

    # Convert kebab-case to PascalCase
    set name (echo $segment | sed 's/-\([a-z]\)/\U\1/g; s/^\([a-z]\)/\U\1/')
    set component {$name}Page

    echo "import { ComingSoon } from \"@/components/pages/coming-soon\"

type Props = {}

const $component = ({}: Props) => {
  return (
    <ComingSoon title=\"$name Page\" targetDate={new Date(\"2026-05-28\")} />
  )
}

export default $component" > $file

    echo "wrote $file"
end
