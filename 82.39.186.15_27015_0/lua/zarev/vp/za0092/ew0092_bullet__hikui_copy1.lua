-- oink.industries
-- lua source: lua/zarev/vp/za0092/ew0092_bullet__hikui_copy1.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24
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
			r3 = (D[9][1] * D[9][1])
			r4 = A.ScaleAttr[4]
			r5 = fma(D[9][2], D[9][2], r3)
			r3 = (D[8][1] * D[8][1])
			r6 = fma(D[8][2], D[8][2], r3)
			r3 = A.ScaleAttr[1]
			r7 = A.ScaleAttr[2]
			r8 = A.ScaleAttr[3]
			r9 = (D[10][1] * D[10][1])
			r10 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[10][2], D[10][2], r9)
			r9 = mn(0.0, r2)
			r2 = fma(D[10][3], D[10][3], r6)
			r6 = (r9 + (-0.0))
			r9 = clamp(r6, 0.0, 1.0)
			r6 = (r8 * 1)
			r8 = fma(D[9][3], D[9][3], r5)
			r5 = (r7 * 1)
			r7 = sqrt(r8)
			r11 = (r9 + r3)
			r3 = sqrt(r10)
			r9 = r10
			r12 = r8
			r13 = r2
			K[20] = (r6 * D[3][4])
			r6 = (r11 * 1)
			r11 = sqrt(r2)
			r14 = (r3 > 0.0)
			r3 = (r7 > 0.0)
			if r14 then
				r7 = rsq(r10)
				r9 = r7
			end
			r7 = r9
			if r3 then
				r10 = rsq(r8)
				r12 = r10
			end
			K[19] = (r6 * D[3][2])
			K[13] = (r11 > 0.0)
			r11 = A.LocalVecAttr[1]
			r6 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r8 = (r1 + D[2][4])
			K[10] = (r5 * D[3][3])
			r5 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r15 = A.LocalPosAttr[3]
			r16 = (K[19] * K[19])
			r17 = r6
			r18 = r10
			r19 = (r8 * r8)
			r20 = fma(K[10], K[10], r16)
			r16 = r20
			r20 = (r19 * 0)
			r19 = (r20 * 0.5)
			r21 = (r19 * (-1))
			r19 = (r20 * 0.5)
			r22 = (r19 * 0)
			r19 = (r20 * 0.5)
			r20 = (r19 * 0)
			r19 = r8
			if r14 then
				r23 = (r9 * D[10][1])
				r24 = r23
			else
				r24 = 0
			end
			K[15] = r24
			if (not r14) then
				K[15] = 0
			end
			if r14 then
				r24 = (r9 * D[9][1])
				r16 = r24
			end
			K[18] = r16
			if (not r14) then
				K[18] = 0
			end
			r16 = fma(r8, r6, r21)
			r21 = fma(r8, r11, r20)
			if r14 then
				r20 = (r9 * D[8][1])
				r17 = r20
			end
			r20 = fma(r8, r10, r22)
			K[11] = r17
			if (not r14) then
				K[11] = 0
			end
			if r3 then
				r14 = (r12 * D[10][2])
				r19 = r14
			end
			K[22] = r19
			if (not r3) then
				K[22] = 0
			end
			if r3 then
				r19 = (r12 * D[9][2])
				r18 = r19
			end
			K[16] = r18
			if (not r3) then
				K[16] = 0
			end
			r18 = K[16]
			if r3 then
				r19 = (r12 * D[8][2])
				r7 = r19
			end
			K[7] = r7
			if (not r3) then
				K[7] = 0
			end
			if K[13] then
				r3 = rsq(r2)
				r18 = r3
			end
			r3 = fma(r20, r4, r15)
			r15 = fma(r21, r4, r5)
			r5 = fma(r16, r4, r1)
			if K[13] then
				r16 = (r18 * D[8][3])
				r13 = r16
			end
			K[14] = r13
			if K[13] then
				K[17] = (r18 * D[9][3])
			end
			if K[13] then
				r13 = (r18 * D[10][3])
				r18 = r13
			else
				r18 = 0
			end
			K[12] = r18
			if (not K[13]) then
				K[14] = 0
			end
			if (not K[13]) then
				K[12] = 0
			end
			r18 = (r15 * D[6][1])
			r13 = (r15 * D[4][1])
			r16 = (r15 * D[5][1])
			r15 = fma(r5, D[6][2], r18)
			r18 = fma(r5, D[4][2], r13)
			r13 = fma(r5, D[5][2], r16)
			r16 = fma(r3, D[6][3], r15)
			r15 = fma(r3, D[4][3], r18)
			r18 = fma(r3, D[5][3], r13)
			K[21] = (r15 + D[4][4])
			K[8] = (r16 + D[6][4])
			K[9] = (r18 + D[5][4])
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
			r6 = (K[20] * r7)
			r7 = (K[19] * r8)
			r8 = (K[10] * r5)
			r5 = (r7 * K[15])
			r9 = (r7 * K[18])
			r10 = r9
			r11 = (r7 * K[11])
			r7 = fma(r8, K[22], r5)
			r5 = fma(r8, K[16], r9)
			r9 = fma(r8, K[7], r11)
			if K[13] then
				r10 = K[17]
			end
			r8 = r10
			if (not K[13]) then
				r8 = 0
			end
			r10 = fma(r6, K[14], r9)
			r9 = fma(r6, K[12], r7)
			r7 = fma(r6, r8, r5)
			r5 = (K[21] + r10)
			r10 = (K[9] + r7)
			r7 = (r5 * W[10][1])
			r8 = (K[8] + r9)
			r9 = (r5 * W[8][1])
			r6 = (r5 * W[11][1])
			r11 = fma(r10, W[10][2], r7)
			r7 = (r5 * W[9][1])
			r5 = fma(r10, W[8][2], r9)
			r9 = fma(r10, W[11][2], r6)
			r6 = fma(r8, W[10][3], r11)
			r11 = fma(r10, W[9][2], r7)
			r7 = fma(r8, W[8][3], r5)
			r5 = fma(r8, W[11][3], r9)
			r9 = fma(r8, W[9][3], r11)
			r11 = (r6 + W[10][4])
			r6 = (r9 + W[9][4])
			r9 = (r7 + W[8][4])
			r7 = (r5 + W[11][4])
			r2 = r9
			r3 = r6
			r1 = r11
			r4 = r7
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

