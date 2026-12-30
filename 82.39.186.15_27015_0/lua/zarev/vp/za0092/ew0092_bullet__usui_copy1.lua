-- oink.industries
-- lua source: lua/zarev/vp/za0092/ew0092_bullet__usui_copy1.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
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
			r3 = A.RandomAttr[2]
			r4 = A.RandomAttr[3]
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[9][2], D[9][2], r5)
			r5 = (D[8][1] * D[8][1])
			r7 = (D[10][1] * D[10][1])
			r8 = fma(D[8][2], D[8][2], r5)
			r5 = fma(D[10][2], D[10][2], r7)
			r7 = (r2 + r3)
			r9 = (r3 + r4)
			r10 = (r2 + r4)
			r11 = fma(r7, 0.5, (-0.5))
			r7 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = A.ScaleAttr[1]
			r12 = A.ScaleAttr[2]
			r13 = A.ScaleAttr[3]
			r14 = fma(D[10][3], D[10][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = fma(D[8][3], D[8][3], r8)
			r8 = (r3 * 2.0)
			r15 = floor(r8)
			r8 = (r2 * 2.0)
			r16 = (r4 * 2.0)
			r17 = floor(r8)
			r8 = floor(r16)
			r16 = (r12 * 1)
			r12 = mn(0.0, r2)
			r18 = (r13 * 1)
			r13 = (r11 * 0)
			r11 = (r15 > 0.0)
			r19 = (r11 and 1.0 or 0.0)
			K[11] = (r16 * D[3][3])
			r16 = (r12 + (-0.0))
			r12 = clamp(r16, 0.0, 1.0)
			r16 = (r7 * 0)
			r7 = (r9 * 0)
			r9 = (r15 < 0.0)
			r15 = (r9 and 1.0 or 0.0)
			K[12] = (r18 * D[3][4])
			r18 = (r12 + r10)
			r10 = fma(r13, 2.0, 0)
			r13 = (0.0 - r15)
			r15 = (r13 + r19)
			r13 = (r17 < 0.0)
			r19 = (r13 and 1.0 or 0.0)
			r13 = (r17 > 0.0)
			r17 = (r13 and 1.0 or 0.0)
			r13 = fma(r16, 2.0, 0.0087266461923718452)
			r16 = (r8 < 0.0)
			r12 = (r16 and 1.0 or 0.0)
			r16 = fma(r7, 2.0, 0)
			r7 = (r8 > 0.0)
			r8 = (r7 and 1.0 or 0.0)
			r7 = (0.0 - r19)
			r19 = (r7 + r17)
			r17 = sqrt(r6)
			r7 = (0.0 - r12)
			r12 = (r7 + r8)
			r7 = sqrt(r5)
			r8 = sqrt(r14)
			K[23] = (r17 > 0.0)
			r17 = (r15 * 0)
			r15 = (r7 > 0.0)
			r7 = (r18 * 1)
			K[21] = (r8 > 0.0)
			r8 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r9 = A.InitRotateAttr[3]
			r11 = (r10 * r17)
			r20 = (r12 * 0)
			r12 = (r19 * 0)
			K[9] = (r7 * D[3][2])
			r7 = (r1 + D[2][4])
			r19 = fma(r11, (-2.0), r10)
			r10 = (r13 * r20)
			r11 = A.ScaleAttr[4]
			r21 = (r7 * r7)
			r22 = (r16 * r12)
			r23 = (r17 * r8)
			r17 = fma(r10, (-2.0), r13)
			r10 = fma(r22, (-2.0), r16)
			r16 = fma(r23, (-2.0), r8)
			r8 = (r21 * 0)
			r21 = A.LocalVecAttr[1]
			r23 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r13 = (r12 * r9)
			r12 = (r20 * r18)
			r20 = fma(r13, (-2.0), r9)
			r13 = (r8 * 0.5)
			r9 = (r13 * 0)
			r13 = (r8 * 0.5)
			r24 = (r13 * (-1))
			r13 = fma(r12, (-2.0), r18)
			r18 = (r8 * 0.5)
			r8 = (r18 * 0)
			r18 = (r3 + (-0.5))
			r12 = A.LocalPosAttr[1]
			r25 = A.LocalPosAttr[2]
			r26 = A.LocalPosAttr[3]
			r27 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r28 = fma(r18, 6.2831854820251465, r13)
			r13 = fma(r27, 0, r16)
			r27 = fma(r2, 0, r20)
			r20 = fma(r7, r23, r24)
			r24 = fma(r7, r21, r8)
			r21 = fma(r7, r22, r9)
			r7 = fma(r19, r1, r13)
			r13 = fma(r10, r1, r27)
			r10 = fma(r17, r1, r28)
			r1 = fma(r24, r11, r12)
			r24 = fma(r20, r11, r25)
			r20 = fma(r21, r11, r26)
			r21 = fma(r3, 0, 3)
			r3 = r21
			r21 = cos(r13)
			r26 = (r1 * D[5][1])
			r11 = sin(r7)
			r25 = cos(r7)
			r7 = (r1 * D[6][1])
			r12 = cos(r10)
			r17 = sin(r10)
			r10 = (r1 * D[4][1])
			r1 = sin(r13)
			r13 = fma(r24, D[5][2], r26)
			r26 = fma(r24, D[6][2], r7)
			r7 = fma(r24, D[4][2], r10)
			K[19] = (r21 * r11)
			K[18] = (r21 * r25)
			r10 = (r11 * r12)
			r24 = (r11 * r17)
			r11 = (r25 * r17)
			r28 = (r25 * r12)
			K[25] = (r21 * r17)
			K[27] = (r21 * r12)
			r12 = (0.0 - r11)
			K[15] = fma(r1, r10, r12)
			K[28] = fma(r1, r28, r24)
			r12 = (0.0 - r10)
			K[30] = fma(r1, r11, r12)
			K[7] = fma(r1, r24, r28)
			K[32] = (0.0 - r1)
			r1 = fma(r20, D[5][3], r13)
			r13 = (r4 * 4)
			r4 = r13
			if K[23] then
				r13 = rsq(r6)
				r6 = r13
			else
				r6 = 0
			end
			r13 = fma(r20, D[6][3], r26)
			r26 = fma(r20, D[4][3], r7)
			r7 = r6
			if K[23] then
				K[26] = (r6 * D[10][1])
			end
			if K[23] then
				r20 = (r6 * D[8][1])
				r24 = r20
			else
				r24 = 0
			end
			K[29] = r24
			if K[23] then
				r24 = (r6 * D[9][1])
				r6 = r24
			else
				r6 = 0
			end
			K[31] = r6
			if (not K[23]) then
				K[29] = 0
			end
			if (not K[23]) then
				K[31] = 0
			end
			if r15 then
				r6 = rsq(r5)
				r4 = r6
			end
			r6 = r4
			if (not r15) then
				r7 = 0
			end
			K[14] = r7
			if (not r15) then
				r6 = 0
			end
			K[17] = r6
			if (not r15) then
				r3 = 0
			end
			K[24] = r3
			if r15 then
				r3 = (r6 * D[8][2])
				K[14] = r3
			end
			if r15 then
				r3 = (r6 * D[9][2])
				K[24] = r3
			end
			r3 = K[24]
			if r15 then
				r15 = (r6 * D[10][2])
				K[17] = r15
			end
			if K[21] then
				r15 = rsq(r14)
				r14 = r15
			else
				r14 = 0
			end
			r15 = r14
			if (not K[21]) then
				r15 = 0
			end
			K[10] = r15
			if K[21] then
				r14 = (r15 * D[8][3])
				r3 = r14
			end
			K[16] = r3
			if K[21] then
				K[8] = (r15 * D[9][3])
			end
			if K[21] then
				r3 = (r15 * D[10][3])
				K[10] = r3
			end
			if (not K[21]) then
				K[16] = 0
			end
			K[13] = (r26 + D[4][4])
			K[22] = (r1 + D[5][4])
			K[20] = (r13 + D[6][4])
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
			r6 = (K[11] * r5)
			r5 = (K[12] * r7)
			r7 = (K[9] * r8)
			r8 = (r6 * K[32])
			r9 = (r6 * K[18])
			r10 = (r6 * K[19])
			r11 = (0.0 * r6)
			r6 = fma(r7, K[28], r9)
			r9 = fma(r7, K[15], r10)
			r10 = r9
			r12 = fma(r7, K[27], r8)
			r8 = fma(0.0, r7, r11)
			r11 = fma(K[7], r5, r9)
			if (not K[23]) then
				r10 = 0
			end
			r9 = r10
			if K[23] then
				r9 = K[26]
			end
			r10 = fma(K[25], r5, r12)
			r12 = fma(K[30], r5, r6)
			r6 = fma(0.0, r5, r8)
			r8 = (0.0 + r10)
			r10 = (0.0 + r12)
			r12 = (r8 * K[31])
			r5 = r12
			r7 = (r8 * K[29])
			r13 = fma(r10, K[24], r12)
			if K[21] then
				r5 = K[8]
			end
			r12 = r5
			if (not K[21]) then
				r12 = 0
			end
			r5 = (r8 * r9)
			r9 = fma(r10, K[14], r7)
			r7 = (0.0 + r11)
			r11 = fma(r10, K[17], r5)
			r10 = fma(r7, K[16], r9)
			r9 = fma(r7, r12, r13)
			r13 = (r6 + 1.0)
			r6 = fma(r7, K[10], r11)
			r7 = fma(K[22], r13, r9)
			r9 = fma(K[20], r13, r6)
			r6 = fma(K[13], r13, r10)
			r10 = (r6 * W[0][1])
			r13 = fma(r7, W[0][2], r10)
			r10 = (r6 * W[1][1])
			r11 = fma(r9, W[0][3], r13)
			r13 = fma(r7, W[1][2], r10)
			r10 = (r6 * W[9][1])
			r12 = (r6 * W[2][1])
			r5 = (r6 * W[3][1])
			r8 = (r6 * W[8][1])
			r14 = (r6 * W[11][1])
			r6 = (r11 + W[0][4])
			r11 = fma(r9, W[1][3], r13)
			r13 = fma(r7, W[9][2], r10)
			r10 = fma(r7, W[2][2], r12)
			r12 = fma(r7, W[3][2], r5)
			r5 = fma(r7, W[8][2], r8)
			r8 = fma(r7, W[11][2], r14)
			r7 = (r6 * W[7][1])
			r14 = (r11 + W[1][4])
			r11 = (r6 * W[6][1])
			r6 = fma(r9, W[9][3], r13)
			r13 = fma(r9, W[2][3], r10)
			r10 = fma(r9, W[3][3], r12)
			r12 = fma(r9, W[8][3], r5)
			r5 = fma(r9, W[11][3], r8)
			r9 = fma(r14, W[7][2], r7)
			r7 = fma(r14, W[6][2], r11)
			r11 = (r13 + W[2][4])
			r13 = (r11 + 0.10000000149011612)
			r11 = (r10 + W[3][4])
			r10 = fma(r13, W[7][3], r9)
			r9 = fma(r11, W[7][4], r10)
			r10 = (1.0 / r9)
			r9 = fma(r13, W[6][3], r7)
			r7 = fma(r11, W[6][4], r9)
			r9 = (r6 + W[9][4])
			r6 = (r7 * r10)
			r10 = (r5 + W[11][4])
			r5 = (r12 + W[8][4])
			r12 = (r6 * r10)
			r2 = r5
			r3 = r9
			r1 = r12
			r4 = r10
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

