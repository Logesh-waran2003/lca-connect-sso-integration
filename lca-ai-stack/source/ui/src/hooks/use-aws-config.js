// Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
// SPDX-License-Identifier: Apache-2.0
import { useState, useEffect } from 'react';
import Amplify from 'aws-amplify';
import awsExports from '../aws-exports';

const useAwsConfig = () => {
  const [awsConfig, setAwsConfig] = useState();
  useEffect(() => {
    // Check if this is a Connect agent (skip some Cognito config)
    const params = new URLSearchParams(window.location.search);
    const agentId = params.get('agentId');

    if (agentId) {
      // Minimal config for Connect agents - use IAM auth for AppSync
      const minimalConfig = {
        ...awsExports,
        oauth: {},
        aws_appsync_authenticationType: 'AWS_IAM',
      };
      Amplify.configure(minimalConfig);
      setAwsConfig(minimalConfig);
    } else {
      // Normal Cognito config
      Amplify.configure(awsExports);
      setAwsConfig(awsExports);
    }
  }, []);
  return awsConfig;
};

export default useAwsConfig;
