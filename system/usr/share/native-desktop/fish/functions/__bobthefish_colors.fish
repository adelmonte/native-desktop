function __bobthefish_colors -S -a color_scheme -d 'Define colors used by bobthefish'
  # Colors from your main colorscheme
  set -l bg          d8dee9   # background - matches background
  set -l fg          D8E1F2   # foreground - matches foreground
  set -l blue        5e81ac   # blue - matches color6 
  set -l blue_light  A0CEF4   # light blue - matches color14
  set -l green       9BCA96   # green - matches color2
  set -l yellow      EACB8B   # yellow - matches color3
  set -l red         ED6B72   # red - matches color1
  set -l magenta     C796C7   # magenta - matches color5
  set -l orange      E89B6B   # orange - matches color4
  
  # Core segments 
  set -x color_initial_segment_exit     $red $bg --bold
  set -x color_initial_segment_private  $red $bg          # Changed to match path_nowrite (red)
  set -x color_initial_segment_su       $green $bg --bold
  set -x color_initial_segment_jobs     $red $bg --bold
  
  # Path segments
  set -x color_path                     $blue $bg
  set -x color_path_basename            $blue $bg --bold
  set -x color_path_nowrite             $red $bg
  set -x color_path_nowrite_basename    $red $bg --bold
  
  # Git segments
  set -x color_repo                     $green $bg
  set -x color_repo_work_tree           $blue $bg --bold
  set -x color_repo_dirty               $red $bg
  set -x color_repo_staged              $green $bg
  
  # Mode and status segments
  set -x color_vi_mode_default          $blue $bg --bold
  set -x color_vi_mode_insert           $magenta $bg --bold
  set -x color_vi_mode_visual           $green $bg --bold
  
  # Additional segments
  set -x color_vagrant                  $green $bg --bold
  set -x color_aws_vault                $blue $bg
  set -x color_aws_vault_expired        $red $bg
  set -x color_username                 $blue $bg --bold
  set -x color_hostname                 $blue $bg
  set -x color_rvm                      $magenta $bg --bold
  set -x color_virtualfish              $blue $bg --bold
  set -x color_virtualgo                $blue $bg --bold
  set -x color_desk                     $orange $bg --bold
  set -x color_nix                      $blue $bg --bold

  # Missing definitions (referenced in fish_prompt.fish)
  set -x color_k8s                      $blue $bg --bold
  set -x color_node                     $green $bg --bold
  set -x color_screen                   $yellow $bg --bold
end