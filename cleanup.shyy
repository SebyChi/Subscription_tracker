#!/bin/bash

declare -A singular_map=( ["abonamente"]="abonament" ["product"]="product" )

for RESOURCE in abonamente product; do
  MODEL=${singular_map[$RESOURCE]}
  PLURAL=$RESOURCE

  echo "🔪 Removing $RESOURCE..."

  # Models
  rm -f app/models/${MODEL}.rb

  # Controllers
  rm -f app/controllers/${PLURAL}_controller.rb

  # Views
  rm -rf app/views/${PLURAL}

  # Routes
  sed -i '' "/resources :${PLURAL}/d" config/routes.rb

  # Minitest files
  rm -f test/models/${MODEL}_test.rb
  rm -f test/controllers/${PLURAL}_controller_test.rb
  rm -f test/fixtures/${PLURAL}.yml

  # RSpec files
  rm -f spec/models/${MODEL}_spec.rb
  rm -f spec/controllers/${PLURAL}_controller_spec.rb
  rm -f spec/requests/${PLURAL}_spec.rb
  rm -f spec/factories/${PLURAL}.rb

  # Migrations
  find db/migrate -type f -name "*${MODEL}*" -exec rm {} +
  find db/migrate -type f -name "*${PLURAL}*" -exec rm {} +

  echo "✅ Cleaned $RESOURCE"
done
