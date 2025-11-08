import { OpenFgaClient, type UserClientConfigurationParams } from '@openfga/sdk';
import { config } from 'dotenv';
import fs from 'node:fs';
import path from 'node:path';

config();

const ROOT_DIR = path.resolve(__dirname, '..');

function readValue(name: string, fallbackFile: string): string | undefined {
  const fromEnv = process.env[name];
  if (fromEnv && fromEnv.trim().length > 0) {
    return fromEnv.trim();
  }

  const filePath = path.join(ROOT_DIR, fallbackFile);
  if (fs.existsSync(filePath)) {
    return fs.readFileSync(filePath, 'utf-8').trim();
  }

  return undefined;
}

function buildClient(storeId: string) {
  const apiUrl = process.env.OPENFGA_API_URL ?? 'http://localhost:8080';
  const url = new URL(apiUrl);
  const apiScheme = url.protocol.replace(':', '');
  const apiHost = url.host;
  const token = process.env.OPENFGA_API_TOKEN;
  const config: UserClientConfigurationParams = {
    apiScheme,
    apiHost,
    storeId
  };

  if (token) {
    config.baseOptions = {
      headers: { Authorization: `Bearer ${token}` }
    };
  }

  return new OpenFgaClient(config);
}

async function main() {
  const storeId = readValue('OPENFGA_STORE_ID', 'store.id');
  if (!storeId) {
    throw new Error('Store ID not found. Set OPENFGA_STORE_ID or run make create-store');
  }

  const authorizationModelId = readValue('OPENFGA_MODEL_ID', '.openfga-model');
  if (!authorizationModelId) {
    throw new Error('Authorization model ID not found. Run make apply-model or set OPENFGA_MODEL_ID');
  }

  const client = buildClient(storeId);
  const subject = process.env.SUBJECT ?? 'user:alice';
  const document = process.env.DOCUMENT ?? 'document:roadmap';
  const relation = process.env.RELATION ?? 'viewer';

  const checkResponse = await client.check(
    {
      user: subject,
      relation,
      object: document
    },
    { authorizationModelId }
  );

  console.log(`\n[Check] ${subject} -> ${relation} on ${document}: ${checkResponse.allowed ? 'ALLOWED' : 'DENIED'}`);

  const listObjectsResponse = await client.listObjects(
    {
      type: 'document',
      relation,
      user: subject
    },
    { authorizationModelId }
  );

  console.log('\n[ListObjects] documents visible to', subject);
  console.log(listObjectsResponse.objects);
}

main().catch((err) => {
  console.error('Failed to run sample:', err.message);
  process.exit(1);
});
