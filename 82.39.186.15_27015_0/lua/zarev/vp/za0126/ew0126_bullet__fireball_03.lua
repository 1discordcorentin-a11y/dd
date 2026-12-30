-- oink.industries
-- lua source: lua/zarev/vp/za0126/ew0126_bullet__fireball_03.lua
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
			r3 = (D[10][1] * D[10][1])
			r4 = A.ScaleAttr[4]
			r5 = (D[9][1] * D[9][1])
			r6 = (D[8][1] * D[8][1])
			r7 = fma(D[10][2], D[10][2], r3)
			r3 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[8][2], D[8][2], r6)
			r6 = A.ScaleAttr[1]
			r8 = A.ScaleAttr[2]
			r9 = A.ScaleAttr[3]
			r10 = mn(0.0, r2)
			r2 = (r10 + (-0.0))
			r10 = clamp(r2, 0.0, 1.0)
			r2 = (r10 + r6)
			r6 = fma(D[10][3], D[10][3], r7)
			r7 = fma(D[9][3], D[9][3], r3)
			r3 = r7
			r10 = r6
			r11 = (r9 * 1)
			r9 = sqrt(r6)
			r12 = fma(D[8][3], D[8][3], r5)
			r5 = sqrt(r12)
			K[14] = (r11 * D[3][4])
			r11 = r12
			r13 = (r5 > 0.0)
			r5 = sqrt(r7)
			if r13 then
				r14 = rsq(r12)
				r11 = r14
			end
			r14 = (r5 > 0.0)
			r5 = (r8 * 1)
			K[17] = (r9 > 0.0)
			r9 = (r2 * 1)
			K[19] = (r5 * D[3][3])
			r5 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r8 = A.LocalPosAttr[3]
			r12 = A.LocalVecAttr[1]
			r15 = A.LocalVecAttr[2]
			r16 = A.LocalVecAttr[3]
			r17 = (r1 + D[2][4])
			K[15] = (r9 * D[3][2])
			r9 = r16
			r1 = (r17 * r17)
			r18 = (r1 * 0)
			r1 = (r18 * 0.5)
			r19 = (r1 * (-1))
			r1 = (r18 * 0.5)
			r20 = (r1 * 0)
			r1 = (r18 * 0.5)
			r21 = (r1 * 0)
			r1 = r20
			r22 = fma(r17, r12, r21)
			r12 = r18
			r18 = r17
			if r14 then
				r21 = rsq(r7)
				r3 = r21
			end
			if r13 then
				r21 = (r11 * D[10][1])
				r12 = r21
			end
			K[10] = r12
			if K[17] then
				r12 = rsq(r6)
				r10 = r12
			end
			if (not r13) then
				K[10] = 0
			end
			r12 = fma(r17, r15, r19)
			r19 = fma(r17, r16, r20)
			if (not r14) then
				r9 = 0
			end
			r17 = fma(r22, r4, r5)
			K[16] = r9
			if r13 then
				r9 = (r11 * D[9][1])
				r22 = r9
			else
				r22 = 0
			end
			K[9] = r22
			if r13 then
				r22 = (r11 * D[8][1])
				r11 = r22
			else
				r11 = 0
			end
			K[22] = r11
			if r14 then
				r11 = (r3 * D[10][2])
				K[16] = r11
			end
			if r14 then
				r11 = (r3 * D[9][2])
				r18 = r11
			end
			K[18] = r18
			if r14 then
				r18 = (r3 * D[8][2])
				r1 = r18
			end
			K[13] = r1
			if (not r13) then
				K[9] = 0
			end
			if (not r13) then
				K[22] = 0
			end
			r13 = fma(r12, r4, r2)
			if (not r14) then
				K[18] = 0
			end
			r12 = K[18]
			if (not r14) then
				K[13] = 0
			end
			r14 = fma(r19, r4, r8)
			if K[17] then
				r4 = (r10 * D[10][3])
				r12 = r4
			end
			K[20] = r12
			if (not K[17]) then
				K[20] = 0
			end
			if K[17] then
				K[21] = (r10 * D[9][3])
			end
			if K[17] then
				r12 = (r10 * D[8][3])
				r10 = r12
			else
				r10 = 0
			end
			K[12] = r10
			if (not K[17]) then
				K[12] = 0
			end
			r10 = (r17 * D[6][1])
			r12 = (r17 * D[4][1])
			r4 = (r17 * D[5][1])
			r17 = fma(r13, D[6][2], r10)
			r10 = fma(r13, D[4][2], r12)
			r12 = fma(r13, D[5][2], r4)
			r4 = fma(r14, D[6][3], r17)
			r17 = fma(r14, D[4][3], r10)
			r10 = fma(r14, D[5][3], r12)
			K[11] = (r17 + D[4][4])
			K[8] = (r10 + D[5][4])
			K[7] = (r4 + D[6][4])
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
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[19] * r5)
			r5 = (K[15] * r8)
			r8 = (K[14] * r7)
			r7 = (r5 * K[10])
			r9 = r7
			r10 = fma(r6, K[16], r7)
			r7 = (r5 * K[9])
			r11 = (r5 * K[22])
			r5 = fma(r6, K[18], r7)
			r7 = fma(r6, K[13], r11)
			if K[17] then
				r9 = K[21]
			end
			r11 = r9
			if (not K[17]) then
				r11 = 0
			end
			r9 = fma(r8, K[20], r10)
			r10 = fma(r8, r11, r5)
			r11 = fma(r8, K[12], r7)
			r7 = (K[11] + r11)
			r11 = (r7 * W[10][1])
			r8 = (r7 * W[8][1])
			r5 = (r7 * W[11][1])
			r6 = (K[8] + r10)
			r10 = (r7 * W[9][1])
			r7 = fma(r6, W[10][2], r11)
			r11 = fma(r6, W[8][2], r8)
			r8 = fma(r6, W[11][2], r5)
			r5 = fma(r6, W[9][2], r10)
			r10 = (K[7] + r9)
			r9 = fma(r10, W[8][3], r11)
			r11 = fma(r10, W[10][3], r7)
			r7 = fma(r10, W[11][3], r8)
			r8 = fma(r10, W[9][3], r5)
			r5 = (r11 + W[10][4])
			r11 = (r9 + W[8][4])
			r9 = (r7 + W[11][4])
			r7 = (r8 + W[9][4])
			r3 = r11
			r2 = r7
			r1 = r5
			r4 = r9
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

