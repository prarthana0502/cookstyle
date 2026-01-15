# frozen_string_literal: true
#
# Copyright:: 2024, Chef Software Inc.
# Author:: Your Name
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
# http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

require 'spec_helper'

describe RuboCop::Cop::Chef::Correctness::ExecuteWithoutCreates, :config do
  it 'registers an offense when execute resource has no creates attribute' do
    expect_offense(<<~RUBY)
      execute 'install package' do
        command 'apt-get install my-package'
      end
      ^^^ execute resource should have a creates attribute to prevent the resource from running on every convergence.
    RUBY
  end

  it 'registers an offense when execute has command but no creates' do
    expect_offense(<<~RUBY)
      execute 'download and install' do
        command 'wget https://example.com/installer.sh && bash installer.sh'
        timeout 300
      end
      ^^^ execute resource should have a creates attribute to prevent the resource from running on every convergence.
    RUBY
  end

  it 'does not register an offense when execute has creates attribute' do
    expect_no_offenses(<<~RUBY)
      execute 'install package' do
        command 'apt-get install my-package'
        creates '/usr/bin/my-package'
      end
    RUBY
  end

  it 'does not register an offense when execute has creates as first attribute' do
    expect_no_offenses(<<~RUBY)
      execute 'install package' do
        creates '/usr/bin/my-package'
        command 'apt-get install my-package'
      end
    RUBY
  end

  it 'does not register an offense when execute has creates with absolute path' do
    expect_no_offenses(<<~RUBY)
      execute 'setup database' do
        command '/opt/db/setup.sh'
        creates '/var/lib/database_initialized'
      end
    RUBY
  end

  it 'does not register an offense when execute has multiple attributes including creates' do
    expect_no_offenses(<<~RUBY)
      execute 'compile package' do
        command 'make && make install'
        cwd '/opt/src'
        creates '/usr/local/bin/myapp'
        user 'root'
        timeout 600
      end
    RUBY
  end
end
