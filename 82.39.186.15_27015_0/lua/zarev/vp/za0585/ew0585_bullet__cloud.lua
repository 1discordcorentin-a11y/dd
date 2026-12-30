-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_bullet__cloud.lua
local H = ...
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[1]
			r3 = A.ScaleAttr[4]
			r4 = (D[9][1] * D[9][1])
			r5 = (D[8][1] * D[8][1])
			r6 = (D[10][1] * D[10][1])
			r7 = fma(D[8][2], D[8][2], r5)
			r5 = fma(D[10][2], D[10][2], r6)
			r6 = A.ScaleAttr[1]
			r8 = A.ScaleAttr[2]
			r9 = A.ScaleAttr[3]
			r10 = fma(D[9][2], D[9][2], r4)
			r4 = mn(0.0, r2)
			r2 = fma(D[9][3], D[9][3], r10)
			r10 = fma(D[8][3], D[8][3], r7)
			r7 = sqrt(r10)
			r11 = (r4 + (-0.0))
			r4 = clamp(r11, 0.0, 1.0)
			r11 = (r8 * 1)
			r8 = (r9 * 1)
			r9 = (r4 + r6)
			r4 = sqrt(r2)
			r6 = fma(D[10][3], D[10][3], r5)
			K[8] = (r11 * D[3][3])
			K[15] = (r8 * D[3][4])
			r8 = r10
			r11 = r2
			r5 = r6
			r12 = (r4 > 0.0)
			r4 = (r9 * 1)
			r9 = (r7 > 0.0)
			r7 = sqrt(r6)
			K[18] = (r4 * D[3][2])
			if r9 then
				r4 = rsq(r10)
				r8 = r4
			end
			r4 = (r7 > 0.0)
			r7 = A.LocalVecAttr[1]
			r10 = A.LocalVecAttr[2]
			r13 = A.LocalVecAttr[3]
			r14 = (r1 + D[2][4])
			r1 = r7
			r15 = (r14 * r14)
			r16 = (r15 * 0)
			r15 = (r16 * 0.5)
			r17 = (r15 * 0)
			r15 = (r16 * 0.5)
			r18 = (r15 * (-1))
			r15 = (r16 * 0.5)
			r16 = (r15 * 0)
			r15 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r20 = A.LocalPosAttr[3]
			if r9 then
				r21 = (r8 * D[10][1])
				r22 = r21
			else
				r22 = 0
			end
			K[7] = r22
			if r12 then
				r22 = rsq(r2)
				r11 = r22
			end
			r22 = r11
			if r9 then
				r2 = (r8 * D[8][1])
				r21 = r2
			else
				r21 = 0
			end
			K[13] = r21
			if r9 then
				r21 = (r8 * D[9][1])
				r8 = r21
			else
				r8 = 0
			end
			K[16] = r8
			if (not r9) then
				K[7] = 0
			end
			if (not r9) then
				K[13] = 0
			end
			if (not r9) then
				K[16] = 0
			end
			r9 = fma(r14, r10, r18)
			r10 = fma(r14, r7, r17)
			r7 = fma(r14, r13, r16)
			r13 = r10
			if r12 then
				r14 = (r11 * D[10][2])
				r1 = r14
			end
			K[17] = r1
			if (not r12) then
				K[17] = 0
			end
			if r12 then
				r1 = (r11 * D[8][2])
				r14 = r1
			else
				r14 = 0
			end
			K[11] = r14
			if r12 then
				r14 = (r11 * D[9][2])
				r22 = r14
			end
			r14 = fma(r10, r3, r15)
			K[20] = r22
			if r4 then
				r22 = rsq(r6)
				r13 = r22
			end
			r22 = r13
			if (not r12) then
				K[11] = 0
			end
			if (not r12) then
				K[20] = 0
			end
			r12 = fma(r7, r3, r20)
			r20 = fma(r9, r3, r19)
			if r4 then
				r19 = (r13 * D[8][3])
				r5 = r19
			end
			K[19] = r5
			if r4 then
				r5 = (r13 * D[9][3])
				r19 = r5
			else
				r19 = 0
			end
			K[21] = r19
			if r4 then
				r19 = (r13 * D[10][3])
				r22 = r19
			end
			K[12] = r22
			if (not r4) then
				K[12] = 0
			end
			if (not r4) then
				K[19] = 0
			end
			if (not r4) then
				K[21] = 0
			end
			r4 = (r14 * D[6][1])
			r22 = (r14 * D[5][1])
			r19 = (r14 * D[4][1])
			r14 = fma(r20, D[6][2], r4)
			r4 = fma(r20, D[5][2], r22)
			r22 = fma(r20, D[4][2], r19)
			r19 = fma(r12, D[6][3], r14)
			r14 = fma(r12, D[5][3], r4)
			r4 = fma(r12, D[4][3], r22)
			K[14] = (r4 + D[4][4])
			K[10] = (r19 + D[6][4])
			K[9] = (r14 + D[5][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[8] * r5)
			r5 = (K[15] * r7)
			r7 = (K[18] * r8)
			r8 = (r7 * K[7])
			r9 = (r7 * K[13])
			r10 = (r7 * K[16])
			r7 = fma(r6, K[17], r8)
			r8 = fma(r6, K[11], r9)
			r9 = fma(r6, K[20], r10)
			r6 = fma(r5, K[12], r7)
			r7 = fma(r5, K[19], r8)
			r8 = fma(r5, K[21], r9)
			r5 = (K[14] + r7)
			r7 = (K[10] + r6)
			r6 = (K[9] + r8)
			r8 = (r5 * W[10][1])
			r9 = (r5 * W[8][1])
			r10 = (r5 * W[11][1])
			r11 = (r5 * W[9][1])
			r5 = fma(r6, W[8][2], r9)
			r9 = fma(r6, W[11][2], r10)
			r10 = fma(r6, W[9][2], r11)
			r11 = fma(r7, W[8][3], r5)
			r5 = fma(r7, W[11][3], r9)
			r9 = fma(r6, W[10][2], r8)
			r6 = fma(r7, W[9][3], r10)
			r10 = fma(r7, W[10][3], r9)
			r9 = (r10 + W[10][4])
			r10 = (r11 + W[8][4])
			r11 = (r5 + W[11][4])
			r5 = (r6 + W[9][4])
			r3 = r10
			r2 = r5
			r1 = r9
			r4 = r11
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

