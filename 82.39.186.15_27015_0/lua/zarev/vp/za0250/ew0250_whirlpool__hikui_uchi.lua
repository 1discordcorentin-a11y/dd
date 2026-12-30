-- oink.industries
-- lua source: lua/zarev/vp/za0250/ew0250_whirlpool__hikui_uchi.lua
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
			r2 = (D[9][1] * D[9][1])
			r3 = A.RandomAttr[1]
			r4 = (D[8][1] * D[8][1])
			r5 = A.ScaleAttr[4]
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r7 = A.ScaleAttr[1]
			r8 = A.ScaleAttr[2]
			r9 = A.ScaleAttr[3]
			r10 = fma(D[10][2], D[10][2], r4)
			r4 = mn(0.0, r3)
			r3 = fma(D[9][3], D[9][3], r6)
			r6 = (r4 + (-0.0))
			r4 = clamp(r6, 0.0, 1.0)
			r6 = fma(D[10][3], D[10][3], r10)
			r10 = sqrt(r3)
			r11 = sqrt(r6)
			r12 = (r9 * 1)
			r9 = (r4 + r7)
			r7 = r3
			r4 = r6
			K[16] = (r12 * D[3][4])
			r12 = fma(D[8][3], D[8][3], r2)
			r2 = sqrt(r12)
			r13 = (r10 > 0.0)
			K[22] = (r11 > 0.0)
			r11 = r12
			r10 = (r2 > 0.0)
			if r10 then
				r2 = rsq(r12)
				r11 = r2
			end
			r2 = (r8 * 1)
			r8 = (r9 * 1)
			r9 = (r1 + D[2][4])
			r1 = A.LocalVecAttr[1]
			r12 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			K[10] = (r2 * D[3][3])
			r2 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r16 = A.LocalPosAttr[3]
			K[19] = (r8 * D[3][2])
			r8 = r14
			r17 = (r9 * r9)
			r18 = (r17 * 0)
			r17 = (r18 * 0.5)
			r19 = (r17 * (-1))
			r17 = (r18 * 0.5)
			r20 = (r17 * 0)
			r17 = (r18 * 0.5)
			r18 = (r17 * 0)
			r17 = r20
			if r13 then
				r21 = rsq(r3)
				r7 = r21
			end
			r21 = r7
			if r10 then
				r3 = (r11 * D[8][1])
				r22 = r3
			else
				r22 = 0
			end
			K[13] = r22
			if K[22] then
				r22 = rsq(r6)
				r4 = r22
			end
			r22 = r4
			if r10 then
				r6 = (r11 * D[9][1])
				r3 = r6
			else
				r3 = 0
			end
			K[7] = r3
			if r10 then
				r3 = (r11 * D[10][1])
				r11 = r3
			else
				r11 = 0
			end
			K[20] = r11
			if (not r10) then
				K[13] = 0
			end
			if (not r10) then
				K[7] = 0
			end
			if (not r10) then
				K[20] = 0
			end
			r10 = fma(r9, r12, r19)
			r12 = fma(r9, r1, r18)
			r1 = fma(r9, r14, r20)
			if r13 then
				r20 = (r7 * D[8][2])
				r8 = r20
			end
			K[18] = r8
			if (not r13) then
				K[18] = 0
			end
			if r13 then
				r8 = (r7 * D[9][2])
				r17 = r8
			end
			r8 = fma(r10, r5, r15)
			K[14] = r17
			if (not r13) then
				K[14] = 0
			end
			if r13 then
				r17 = (r7 * D[10][2])
				r21 = r17
			end
			K[11] = r21
			if (not r13) then
				K[11] = 0
			end
			r13 = fma(r12, r5, r2)
			r12 = fma(r1, r5, r16)
			if K[22] then
				K[17] = (r4 * D[8][3])
			end
			if K[22] then
				r1 = (r4 * D[9][3])
				r5 = r1
			else
				r5 = 0.99999988079071045
			end
			K[8] = r5
			if K[22] then
				r5 = (r4 * D[10][3])
				r22 = r5
			end
			K[21] = r22
			if (not K[22]) then
				K[8] = 0
			end
			if (not K[22]) then
				K[21] = 0
			end
			r22 = (r13 * D[4][1])
			r5 = (r13 * D[5][1])
			r4 = (r13 * D[6][1])
			r13 = fma(r8, D[4][2], r22)
			r22 = fma(r8, D[5][2], r5)
			r5 = fma(r8, D[6][2], r4)
			r4 = fma(r12, D[5][3], r22)
			r22 = fma(r12, D[6][3], r5)
			r5 = fma(r12, D[4][3], r13)
			K[15] = (r5 + D[4][4])
			K[12] = (r4 + D[5][4])
			K[9] = (r22 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[16] * r7)
			r7 = (K[19] * r6)
			r6 = (K[10] * r8)
			r8 = r6
			r9 = (r7 * K[13])
			r10 = (r7 * K[7])
			r11 = (r7 * K[20])
			r7 = fma(r6, K[18], r9)
			r9 = fma(r6, K[14], r10)
			r10 = fma(r6, K[11], r11)
			if K[22] then
				r8 = K[17]
			end
			r11 = r8
			if (not K[22]) then
				r11 = 0
			end
			r8 = fma(r5, r11, r7)
			r7 = fma(r5, K[8], r9)
			r9 = fma(r5, K[21], r10)
			r10 = (K[15] + r8)
			r8 = (K[12] + r7)
			r7 = (r10 * W[2][1])
			r5 = (r10 * W[3][1])
			r11 = (r10 * W[1][1])
			r6 = (r10 * W[0][1])
			r12 = (r10 * W[11][1])
			r13 = (r10 * W[8][1])
			r14 = (r10 * W[9][1])
			r10 = fma(r8, W[2][2], r7)
			r7 = fma(r8, W[3][2], r5)
			r5 = fma(r8, W[1][2], r11)
			r11 = fma(r8, W[0][2], r6)
			r6 = fma(r8, W[11][2], r12)
			r12 = fma(r8, W[8][2], r13)
			r13 = fma(r8, W[9][2], r14)
			r14 = (K[9] + r9)
			r9 = fma(r14, W[1][3], r5)
			r5 = fma(r14, W[0][3], r11)
			r11 = fma(r14, W[2][3], r10)
			r10 = fma(r14, W[3][3], r7)
			r7 = fma(r14, W[11][3], r6)
			r6 = fma(r14, W[8][3], r12)
			r12 = fma(r14, W[9][3], r13)
			r13 = (r5 + W[0][4])
			r5 = (r9 + W[1][4])
			r9 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = fma(r5, W[7][2], r9)
			r9 = fma(r5, W[6][2], r14)
			r5 = (r11 + W[2][4])
			r11 = (r5 + 0)
			r5 = (r10 + W[3][4])
			r10 = fma(r11, W[7][3], r13)
			r13 = fma(r5, W[7][4], r10)
			r10 = (1.0 / r13)
			r13 = fma(r11, W[6][3], r9)
			r11 = fma(r5, W[6][4], r13)
			r5 = (r11 * r10)
			r10 = (r7 + W[11][4])
			r7 = (r6 + W[8][4])
			r6 = (r12 + W[9][4])
			r12 = (r5 * r10)
			r3 = r7
			r4 = r6
			r1 = r12
			r2 = r10
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

