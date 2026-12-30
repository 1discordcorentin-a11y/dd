-- oink.industries
-- lua source: lua/zarev/vp/za0092/ew0092_bullet__takai_copy1.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23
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
		r2 = r3
		if K[5] then
			r2 = W[18][2]
		end
		if K[5] then
			r3 = (r2 * 5.0)
			K[4] = f2i(r3)
		end
		if (not K[6]) then
		else
			r3 = A.RandomAttr[1]
			r2 = (D[9][1] * D[9][1])
			r4 = A.ScaleAttr[4]
			r5 = (D[8][1] * D[8][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[8][2], D[8][2], r5)
			r5 = (D[10][1] * D[10][1])
			r7 = fma(D[10][2], D[10][2], r5)
			r5 = A.ScaleAttr[1]
			r8 = A.ScaleAttr[2]
			r9 = A.ScaleAttr[3]
			r10 = fma(D[9][3], D[9][3], r6)
			r6 = mn(0.0, r3)
			r3 = fma(D[10][3], D[10][3], r7)
			r7 = sqrt(r3)
			r11 = (r6 + (-0.0))
			r6 = clamp(r11, 0.0, 1.0)
			r11 = (r9 * 1)
			r9 = r10
			r12 = r3
			r13 = sqrt(r10)
			r14 = (r6 + r5)
			r5 = (r7 > 0.0)
			K[21] = (r11 * D[3][4])
			r11 = fma(D[8][3], D[8][3], r2)
			r2 = sqrt(r11)
			r7 = (r13 > 0.0)
			r13 = r11
			r6 = (r8 * 1)
			r8 = (r14 * 1)
			r14 = (r1 + D[2][4])
			r1 = (r2 > 0.0)
			if r1 then
				r2 = rsq(r11)
				r13 = r2
			end
			K[20] = (r6 * D[3][3])
			r6 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			r15 = A.LocalVecAttr[1]
			r16 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			K[10] = (r8 * D[3][2])
			r8 = r16
			r18 = r15
			r19 = (r14 * r14)
			r20 = (r19 * 0)
			r19 = (r20 * 0.5)
			r21 = (r19 * (-1))
			r19 = (r20 * 0.5)
			r22 = (r19 * 0)
			r19 = (r20 * 0.5)
			r20 = (r19 * 0)
			if r7 then
				r19 = rsq(r10)
				r9 = r19
			end
			r19 = r9
			if r1 then
				r10 = (r13 * D[10][1])
				r23 = r10
			else
				r23 = 0
			end
			K[17] = r23
			if r5 then
				r23 = rsq(r3)
				r12 = r23
			end
			r23 = r12
			if (not r1) then
				K[17] = 0
			end
			r3 = fma(r14, r15, r20)
			r15 = fma(r14, r16, r21)
			r16 = fma(r14, r17, r22)
			if (not r7) then
				r8 = 0
			end
			K[18] = r8
			if r1 then
				r8 = (r13 * D[8][1])
				r14 = r8
			else
				r14 = 0
			end
			K[19] = r14
			if r7 then
				r14 = (r9 * D[10][2])
				K[18] = r14
			end
			if r7 then
				r14 = (r9 * D[9][2])
				r18 = r14
			end
			K[11] = r18
			if (not r1) then
				K[19] = 0
			end
			if r7 then
				r18 = (r9 * D[8][2])
				r19 = r18
			end
			K[8] = r19
			if (not r7) then
				K[11] = 0
			end
			r19 = K[11]
			if (not r7) then
				K[8] = 0
			end
			if r1 then
				r7 = (r13 * D[9][1])
				r13 = r7
			else
				r13 = 0
			end
			K[16] = r13
			if (not r1) then
				K[16] = 0
			end
			r1 = fma(r15, r4, r2)
			r2 = fma(r3, r4, r6)
			r6 = fma(r16, r4, r11)
			if r5 then
				r16 = (r12 * D[10][3])
				r19 = r16
			end
			K[15] = r19
			if (not r5) then
				K[15] = 0
			end
			if r5 then
				r19 = (r12 * D[8][3])
				r16 = r19
			else
				r16 = 0.99999988079071045
			end
			K[9] = r16
			if r5 then
				r16 = (r12 * D[9][3])
				r23 = r16
			end
			K[7] = r23
			if (not r5) then
				K[7] = 0
			end
			if (not r5) then
				K[9] = 0
			end
			r5 = (r2 * D[6][1])
			r23 = (r2 * D[4][1])
			r16 = (r2 * D[5][1])
			r2 = fma(r1, D[6][2], r5)
			r5 = fma(r1, D[4][2], r23)
			r23 = fma(r1, D[5][2], r16)
			r16 = fma(r6, D[6][3], r2)
			r2 = fma(r6, D[4][3], r5)
			r5 = fma(r6, D[5][3], r23)
			K[12] = (r2 + D[4][4])
			K[14] = (r16 + D[6][4])
			K[13] = (r5 + D[5][4])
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
			r5 = fma(0.5, (-1), r6)
			r6 = (K[21] * r7)
			r7 = (K[20] * r5)
			r5 = (K[10] * r8)
			r8 = (r5 * K[17])
			r9 = fma(r7, K[18], r8)
			r8 = (r5 * K[19])
			r10 = (r5 * K[16])
			r5 = fma(r7, K[8], r8)
			r8 = fma(r7, K[11], r10)
			r7 = fma(r6, K[7], r8)
			r8 = fma(r6, K[15], r9)
			r9 = fma(r6, K[9], r5)
			r6 = (K[12] + r9)
			r9 = (K[14] + r8)
			r8 = (K[13] + r7)
			r7 = (r6 * W[10][1])
			r5 = (r6 * W[8][1])
			r10 = (r6 * W[11][1])
			r11 = (r6 * W[9][1])
			r6 = fma(r8, W[10][2], r7)
			r7 = fma(r8, W[8][2], r5)
			r5 = fma(r8, W[11][2], r10)
			r10 = fma(r8, W[9][2], r11)
			r8 = fma(r9, W[10][3], r6)
			r6 = fma(r9, W[8][3], r7)
			r7 = fma(r9, W[9][3], r10)
			r10 = fma(r9, W[11][3], r5)
			r9 = (r8 + W[10][4])
			r8 = (r6 + W[8][4])
			r6 = (r7 + W[9][4])
			r7 = (r10 + W[11][4])
			r2 = r8
			r3 = r6
			r1 = r9
			r4 = r7
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

