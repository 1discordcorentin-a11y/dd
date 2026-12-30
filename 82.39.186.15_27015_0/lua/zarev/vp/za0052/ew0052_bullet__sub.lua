-- oink.industries
-- lua source: lua/zarev/vp/za0052/ew0052_bullet__sub.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21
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
			r3 = (D[8][1] * D[8][1])
			r4 = A.ScaleAttr[4]
			r5 = fma(D[8][2], D[8][2], r3)
			r3 = (D[10][1] * D[10][1])
			r6 = (D[9][1] * D[9][1])
			r7 = fma(D[10][2], D[10][2], r3)
			r3 = A.ScaleAttr[1]
			r8 = A.ScaleAttr[2]
			r9 = A.ScaleAttr[3]
			r10 = fma(D[9][2], D[9][2], r6)
			r6 = fma(D[9][3], D[9][3], r10)
			r10 = (r8 * 1)
			r8 = fma(D[8][3], D[8][3], r5)
			r5 = (r9 * 1)
			r9 = mn(0.0, r2)
			r2 = sqrt(r8)
			r11 = (r9 + (-0.0))
			r9 = clamp(r11, 0.0, 1.0)
			K[8] = (r5 * D[3][4])
			r5 = (r9 + r3)
			r9 = sqrt(r6)
			K[20] = (r10 * D[3][3])
			r10 = fma(D[10][3], D[10][3], r7)
			r7 = sqrt(r10)
			r3 = r8
			r11 = r6
			r12 = (r2 > 0.0)
			if r12 then
				r2 = rsq(r8)
				r3 = r2
			end
			K[22] = (r9 > 0.0)
			r9 = (r7 > 0.0)
			r7 = (r5 * 1)
			K[12] = (r7 * D[3][2])
			r7 = (r1 + D[2][4])
			r1 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r2 = A.LocalVecAttr[3]
			r8 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r15 = r2
			r16 = r5
			r17 = (r7 * r7)
			r18 = (r17 * 0)
			r17 = (r18 * 0.5)
			r19 = (r17 * (-1))
			r17 = (r18 * 0.5)
			r20 = (r17 * 0)
			r17 = (r18 * 0.5)
			r18 = (r17 * 0)
			r17 = r19
			if K[22] then
				r21 = rsq(r6)
				r11 = r21
			end
			if r12 then
				r21 = (r3 * D[8][1])
				r6 = r21
			else
				r6 = 0
			end
			K[10] = r6
			if (not r12) then
				K[10] = 0
			end
			r6 = fma(r7, r1, r18)
			r1 = fma(r7, r2, r20)
			if r9 then
				r20 = rsq(r10)
				r15 = r20
			end
			r20 = fma(r7, r5, r19)
			if K[22] then
				r7 = (r11 * D[8][2])
				r16 = r7
			end
			K[21] = r16
			if (not K[22]) then
				K[21] = 0
			end
			if r12 then
				r16 = (r3 * D[10][1])
				r7 = r16
			else
				r7 = 0
			end
			K[7] = r7
			if r12 then
				r7 = (r3 * D[9][1])
				r3 = r7
			else
				r3 = 0
			end
			K[18] = r3
			if (not r12) then
				K[7] = 0
			end
			if (not r12) then
				K[18] = 0
			end
			r12 = fma(r6, r4, r8)
			r8 = fma(r20, r4, r13)
			r20 = fma(r1, r4, r14)
			if K[22] then
				K[13] = (r11 * D[10][2])
			end
			if K[22] then
				r14 = (r11 * D[9][2])
				r17 = r14
			end
			K[11] = r17
			if (not K[22]) then
				K[11] = 0
			end
			if r9 then
				r17 = (r15 * D[10][3])
				r14 = r17
			else
				r14 = 0
			end
			K[14] = r14
			if (not r9) then
				K[14] = 0
			end
			if r9 then
				r14 = (r15 * D[8][3])
				r17 = r14
			else
				r17 = 0.99999988079071045
			end
			K[15] = r17
			if (not r9) then
				K[15] = 0
			end
			if r9 then
				r17 = (r15 * D[9][3])
				r15 = r17
			else
				r15 = 1.4012984643248171e-45
			end
			K[16] = r15
			if (not r9) then
				K[16] = 0
			end
			r9 = (r12 * D[6][1])
			r15 = (r12 * D[5][1])
			r17 = (r12 * D[4][1])
			r12 = fma(r8, D[6][2], r9)
			r9 = fma(r8, D[5][2], r15)
			r15 = fma(r8, D[4][2], r17)
			r8 = fma(r20, D[6][3], r12)
			r12 = fma(r20, D[5][3], r9)
			r9 = fma(r20, D[4][3], r15)
			K[17] = (r9 + D[4][4])
			K[19] = (r12 + D[5][4])
			K[9] = (r8 + D[6][4])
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
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[8] * r7)
			r7 = (K[20] * r5)
			r5 = (K[12] * r8)
			r8 = r5
			r9 = (r5 * K[10])
			r10 = fma(r7, K[21], r9)
			r9 = (r5 * K[7])
			r11 = (r5 * K[18])
			if K[22] then
				r8 = K[13]
			end
			r5 = r8
			if (not K[22]) then
				r5 = 0
			end
			r8 = fma(r7, r5, r9)
			r5 = fma(r7, K[11], r11)
			r7 = fma(r6, K[14], r8)
			r8 = fma(r6, K[15], r10)
			r10 = fma(r6, K[16], r5)
			r6 = (K[17] + r8)
			r8 = (K[19] + r10)
			r10 = (K[9] + r7)
			r7 = (r6 * W[11][1])
			r5 = (r6 * W[10][1])
			r11 = (r6 * W[8][1])
			r9 = (r6 * W[9][1])
			r6 = fma(r8, W[11][2], r7)
			r7 = fma(r8, W[10][2], r5)
			r5 = fma(r8, W[8][2], r11)
			r11 = fma(r8, W[9][2], r9)
			r8 = fma(r10, W[8][3], r5)
			r5 = fma(r10, W[9][3], r11)
			r11 = fma(r10, W[10][3], r7)
			r7 = fma(r10, W[11][3], r6)
			r6 = (r5 + W[9][4])
			r5 = (r7 + W[11][4])
			r7 = (r11 + W[10][4])
			r11 = (r8 + W[8][4])
			r4 = r11
			r2 = r6
			r1 = r7
			r3 = r5
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

