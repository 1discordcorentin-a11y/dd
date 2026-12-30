-- oink.industries
-- lua source: lua/zarev/vp/za0250/ew0250_end__hikui_uchi.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r3 = A.ScaleAttr[1]
			r4 = A.ScaleAttr[2]
			r5 = A.ScaleAttr[3]
			r6 = (D[8][1] * D[8][1])
			r7 = fma(D[8][2], D[8][2], r6)
			r6 = (D[9][1] * D[9][1])
			r8 = (D[10][1] * D[10][1])
			r9 = fma(D[8][3], D[8][3], r7)
			r7 = fma(D[9][2], D[9][2], r6)
			r6 = A.LocalVecAttr[1]
			r10 = A.LocalVecAttr[2]
			r11 = A.LocalVecAttr[3]
			r12 = fma(D[10][2], D[10][2], r8)
			r8 = sqrt(r9)
			r13 = mn(0.0, r2)
			r2 = A.ScaleAttr[4]
			r14 = (r1 + D[2][4])
			r1 = fma(D[9][3], D[9][3], r7)
			r7 = fma(D[10][3], D[10][3], r12)
			r12 = sqrt(r1)
			r15 = sqrt(r7)
			r16 = (r13 + (-0.0))
			r13 = clamp(r16, 0.0, 1.0)
			r16 = r9
			r17 = r1
			r18 = r2
			r19 = (r14 * r14)
			r20 = (r4 * 1)
			r4 = (r8 > 0.0)
			r8 = A.LocalPosAttr[1]
			r21 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			r23 = (r5 * 1)
			r5 = (r13 + r3)
			r13 = r8
			r3 = (r19 * 0)
			if r4 then
				r19 = rsq(r9)
				r16 = r19
			end
			r19 = (r12 > 0.0)
			r9 = (r5 * 1)
			r5 = (r15 > 0.0)
			r15 = r9
			r24 = r16
			r25 = (r3 * 0.5)
			r26 = (r25 * (-1))
			r25 = (r3 * 0.5)
			r27 = (r25 * 0)
			r25 = (r3 * 0.5)
			r3 = (r25 * 0)
			r25 = fma(r14, r10, r26)
			r26 = r14
			r10 = r12
			r12 = r14
			if r19 then
				r28 = rsq(r1)
				r26 = r28
			end
			K[18] = (r9 * D[3][2])
			if r5 then
				r9 = rsq(r7)
				r15 = r9
			end
			r9 = fma(r14, r6, r3)
			K[10] = (r23 * D[3][4])
			if r4 then
				r23 = (r16 * D[10][1])
				r3 = r23
			else
				r3 = 1
			end
			K[17] = r3
			if r4 then
				r3 = (r16 * D[9][1])
				r10 = r3
			end
			r3 = fma(r14, r11, r27)
			K[19] = r10
			if r4 then
				r10 = (r16 * D[8][1])
				r24 = r10
			end
			K[11] = r24
			if (not r4) then
				K[19] = 0
			end
			if (not r4) then
				K[11] = 0
			end
			K[21] = (r20 * D[3][3])
			r20 = fma(r9, r2, r8)
			if r19 then
				r9 = (r26 * D[8][2])
				r17 = r9
			end
			K[9] = r17
			if r19 then
				r17 = (r26 * D[9][2])
				r12 = r17
			end
			K[20] = r12
			if (not r19) then
				K[9] = 0
			end
			if (not r19) then
				K[20] = 0
			end
			r12 = fma(r25, r2, r21)
			r21 = (r20 * D[4][1])
			r25 = r21
			if r5 then
				r17 = (r15 * D[8][3])
				r13 = r17
			end
			K[13] = r13
			if (not r5) then
				K[13] = 0
			end
			r13 = fma(r3, r2, r22)
			r3 = fma(r12, D[4][2], r21)
			r21 = (r20 * D[5][1])
			r22 = r21
			if (not r4) then
				K[17] = 0
			end
			r4 = (r20 * D[6][1])
			if r19 then
				r20 = (r26 * D[10][2])
				r25 = r20
			end
			r20 = fma(r13, D[4][3], r3)
			r3 = fma(r12, D[5][2], r21)
			K[16] = r25
			if (not r19) then
				K[16] = 0
			end
			if r5 then
				r19 = (r15 * D[9][3])
				r18 = r19
			end
			K[7] = r18
			if (not r5) then
				K[7] = 0
			end
			K[15] = (r20 + D[4][4])
			r20 = fma(r12, D[6][2], r4)
			r4 = fma(r13, D[5][3], r3)
			if r5 then
				r3 = (r15 * D[10][3])
				r22 = r3
			end
			K[14] = r22
			if (not r5) then
				K[14] = 0
			end
			r5 = fma(r13, D[6][3], r20)
			K[8] = (r4 + D[5][4])
			K[12] = (r5 + D[6][4])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[18] * r8)
			r8 = (K[10] * r7)
			r7 = (r6 * K[19])
			r9 = (r6 * K[11])
			r10 = (K[21] * r5)
			r5 = fma(r10, K[9], r9)
			r9 = fma(r10, K[20], r7)
			r7 = fma(r8, K[13], r5)
			r5 = (r6 * K[17])
			r6 = fma(r10, K[16], r5)
			r10 = (K[15] + r7)
			r7 = fma(r8, K[7], r9)
			r9 = fma(r8, K[14], r6)
			r6 = (r10 * W[11][1])
			r8 = (r10 * W[10][1])
			r5 = (r10 * W[9][1])
			r11 = (K[8] + r7)
			r7 = (r10 * W[8][1])
			r10 = (K[12] + r9)
			r9 = fma(r11, W[11][2], r6)
			r6 = fma(r11, W[10][2], r8)
			r8 = fma(r11, W[9][2], r5)
			r5 = fma(r11, W[8][2], r7)
			r11 = fma(r10, W[11][3], r9)
			r9 = fma(r10, W[10][3], r6)
			r6 = fma(r10, W[9][3], r8)
			r8 = fma(r10, W[8][3], r5)
			r10 = (r11 + W[11][4])
			r11 = (r9 + W[10][4])
			r9 = (r6 + W[9][4])
			r6 = (r8 + W[8][4])
			r3 = r6
			r4 = r9
			r1 = r11
			r2 = r10
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

