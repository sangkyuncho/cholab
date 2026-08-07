---
title: People
date: 2022-10-24

type: landing


sections:   
  - block: slider
    id: banner
    content:
      interval: 0
      loop: false
      slides:
        - title: ""
          content: ""
          align: center
          background:
            image:
              filename: Lab photo_extended3.jpg
              filters:
                brightness: 1
            position: center bottom
            size: cover
    design:
      is_fullscreen: false
      slide_height: "45vh"
      
  - block: people
    content:
      title: 
      # Choose which groups/teams of users to display.
      #   Edit `user_groups` in each user's profile to add them to one or more of these groups.
      user_groups:
          - Principal Investigator
          - Postdoctoral Fellows
          - Graduate Students
          - Undergraduate Students
          - Alumni
      sort_by: Params.last_name
      sort_ascending: true
    design:
      show_interests: false
      show_role: true
      show_social: true
---