-- oink.industries
-- lua source: lua/zarev/vp/za0452/ew0452_bullet__mesh_smoke_s.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36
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
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = (D[9][1] * D[9][1])
			r5 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r7 = mn(0.0, r4)
			r8 = sqrt(r6)
			r9 = (r7 + (-0.0))
			r7 = clamp(r9, 0.0, 1.0)
			r9 = A.ScaleAttr[1]
			r10 = (r2 > 0.0)
			r11 = (r8 > 0.0)
			r12 = r8
			r8 = r2
			if r10 then
				r2 = rsq(r5)
				r5 = r2
			else
				r5 = 0
			end
			r2 = r5
			if (not r10) then
				r12 = 0
			end
			r5 = r12
			if r11 then
				r12 = rsq(r6)
				r6 = r12
			else
				r6 = 0
			end
			r12 = r6
			if (not r10) then
				r8 = 0
			end
			r6 = r8
			if (not r10) then
				r2 = 0
			end
			r8 = r2
			r13 = (r7 + r9)
			if (not r11) then
				r12 = 0
			end
			r7 = r12
			if r10 then
				r9 = (r2 * D[10][2])
				r5 = r9
			end
			if r10 then
				r9 = (r2 * D[9][2])
				r6 = r9
			end
			if r10 then
				r10 = (r2 * D[8][2])
				r8 = r10
			end
			if r11 then
				r10 = (r12 * D[10][3])
				r2 = r10
			else
				r2 = 0
			end
			if r11 then
				r10 = (r12 * D[9][3])
				r9 = r10
			else
				r9 = 0
			end
			if r11 then
				r11 = (r12 * D[8][3])
				r7 = r11
			end
			r11 = (1.0 / r3)
			r3 = (r1 * r11)
			r11 = A.RandomAttr[2]
			r12 = (r4 * 2.0)
			r10 = floor(r12)
			r12 = A.RandomAttr[3]
			r14 = (r11 * 2.0)
			r15 = floor(r14)
			r14 = (r10 < 0.0)
			r16 = (r14 and 1.0 or 0.0)
			r14 = (r12 * 2.0)
			r17 = floor(r14)
			r14 = (r10 > 0.0)
			r10 = (r14 and 1.0 or 0.0)
			r14 = (r15 < 0.0)
			r18 = (r14 and 1.0 or 0.0)
			r14 = (r15 > 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = (r3 + (-0.15000000596046448))
			r19 = (r3 + 0)
			r20 = (r3 + (-0.05000000074505806))
			r21 = (r17 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = fma(0.47619044577994329, r14, 0.76999998092651367)
			r23 = (r17 > 0.0)
			r17 = (r23 and 1.0 or 0.0)
			r23 = fma(r19, 6.5999995678663312, 0.31999999284744263)
			r24 = fma(r19, 6.5999995678663312, 0.31999999284744263)
			r25 = fma(r19, 6.5999995678663312, 0.31999999284744263)
			r19 = (0.0 - r18)
			r18 = (r19 + r15)
			r15 = fma(r20, 1.1999999850988394, 0.64999997615814209)
			r19 = (0.0 - r22)
			r22 = (r19 + r17)
			r17 = (r4 + r12)
			r19 = (r3 >= 0)
			r26 = (r19 and 1.0 or 0.0)
			r19 = (r3 >= 0.05000000074505806)
			r27 = (r19 and 1.0 or 0.0)
			r19 = (0.0 - r16)
			r16 = (r19 + r10)
			r19 = fma(r20, 1.1999999850988394, 0.64999997615814209)
			r10 = fma(r20, 1.1999999850988394, 0.64999997615814209)
			r20 = (r1 * (-0.074000599547213899))
			r28 = fma(0.47619044577994329, r14, 0.76999998092651367)
			r29 = fma(0.47619044577994329, r14, 0.76999998092651367)
			r14 = fma(r17, 0.5, (-0.5))
			r17 = (r11 + r12)
			r30 = fma(r26, (-0.31999999284744263), 0.31999999284744263)
			r31 = (0.0 - r27)
			r32 = fma(r26, r31, r26)
			r31 = (r4 + r11)
			r33 = fma(r26, (-0.31999999284744263), 0.31999999284744263)
			r34 = fma(r26, (-0.31999999284744263), 0.31999999284744263)
			r26 = (r14 * 0)
			r14 = fma(r17, 0.5, (-0.5))
			r17 = exp2(r20)
			r20 = fma(r23, r32, r30)
			r30 = fma(r31, 0.5, (-0.5))
			r31 = fma(r24, r32, r33)
			r33 = (r3 >= 0.15000000596046448)
			r24 = (r33 and 1.0 or 0.0)
			r33 = (r3 >= 0.99000000953674316)
			r3 = (r33 and 1.0 or 0.0)
			r33 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r35 = A.InitRotateAttr[3]
			r36 = (r14 * 0)
			r14 = fma(r25, r32, r34)
			r32 = (r30 * 0)
			r30 = (0.0 - r24)
			r34 = fma(r27, r30, r27)
			r30 = fma(r36, 2.0, 0)
			r36 = fma(r17, (-19.999995231629555), 19.999995231629555)
			r17 = (r22 * 0)
			r22 = fma(r32, 2.0, 0.24434609711170197)
			r32 = (r18 * 0)
			r18 = fma(r15, r34, r20)
			r20 = (0.0 - r3)
			r15 = fma(r24, r20, r24)
			r24 = fma(r19, r34, r31)
			r19 = fma(r10, r34, r14)
			r34 = A.ScaleAttr[2]
			r10 = (r30 * r17)
			r14 = fma(r26, 2.0, 0)
			r26 = (r16 * 0)
			r16 = fma(r28, r15, r18)
			r28 = (r22 * r32)
			r18 = fma(r21, r15, r24)
			r21 = A.LocalVecAttr[1]
			r24 = A.LocalVecAttr[2]
			r31 = A.LocalVecAttr[3]
			r20 = (r1 + D[2][4])
			r27 = fma(r29, r15, r19)
			r19 = fma(r10, (-2.0), r30)
			r10 = (r14 * r26)
			r30 = fma(r28, (-2.0), r22)
			r28 = (r26 * r35)
			r26 = (r1 < 0.0010000000474974513)
			r22 = (r32 * r33)
			r32 = (r17 * r23)
			r17 = fma(r10, (-2.0), r14)
			r14 = fma(r28, (-2.0), r35)
			r28 = fma(r22, (-2.0), r33)
			r33 = fma(r32, (-2.0), r23)
			r23 = (r20 * (-0.058893721300315914))
			r32 = exp2(r23)
			r23 = fma((-24.496584494012286), r32, 24.496584494012286)
			r32 = (0.0 - r23)
			r23 = (r20 + r32)
			r32 = (r23 * 24.99998658896212)
			r23 = (r32 * 0)
			r32 = (r23 * 0)
			r22 = (r23 * 0)
			r35 = (r23 * 0)
			r23 = (r20 * (-0.058893721300315914))
			r20 = exp2(r23)
			r23 = fma(r20, (-24.99998658896212), 24.99998658896212)
			r20 = fma(r23, r24, r22)
			r22 = fma(r23, r21, r32)
			r32 = fma(r23, r31, r35)
			r35 = (r1 * (-0.058893721300315914))
			r23 = exp2(r35)
			r35 = fma((-24.496584494012286), r23, 24.496584494012286)
			r23 = (0.0 - r35)
			r35 = (r1 + r23)
			r23 = (r35 * 24.99998658896212)
			r35 = (r23 * 0)
			r23 = (r35 * 0)
			r10 = (r35 * 0)
			r15 = (r35 * 0)
			r35 = (r1 * (-0.058893721300315914))
			r1 = exp2(r35)
			r35 = fma(r1, (-24.99998658896212), 24.99998658896212)
			r1 = fma(r35, r24, r10)
			r10 = fma(r35, r31, r15)
			r15 = fma(r35, r21, r23)
			r35 = r15
			r15 = r1
			r1 = r10
			if r26 then
				r26 = (r21 * r21)
				r10 = fma(r24, r24, r26)
				r26 = fma(r31, r31, r10)
				r10 = rsq(r26)
				r26 = (r10 * r21)
				r21 = (r10 * r24)
				r24 = (r10 * r31)
				r10 = fma(r26, (-0.0010000000474974513), r22)
				r26 = fma(r21, (-0.0010000000474974513), r20)
				r21 = fma(r24, (-0.0010000000474974513), r32)
				r35 = r10
				r15 = r26
				r1 = r21
			end
			r21 = (0.0 - r35)
			r35 = (r22 + r21)
			r21 = A.ScaleAttr[4]
			r26 = fma(r3, 1.1699999570846558, r18)
			r18 = fma(r3, 1.1699999570846558, r27)
			r27 = A.ScaleAttr[3]
			r10 = fma(r3, 1.1699999570846558, r16)
			r16 = (r11 + (-0.5))
			r11 = (0.0 - r15)
			r15 = (r20 + r11)
			r11 = A.LocalPosAttr[1]
			r3 = A.LocalPosAttr[2]
			r24 = A.LocalPosAttr[3]
			r31 = (r35 * D[4][1])
			r23 = (r12 + (-0.5))
			r12 = (r4 + (-0.5))
			r4 = fma(r16, 0, r33)
			r33 = (0.0 - r1)
			r1 = (r32 + r33)
			r33 = (r35 * D[5][1])
			r16 = fma(r15, D[4][2], r31)
			r31 = fma(r23, 0, r14)
			r14 = (r35 * D[6][1])
			r35 = fma(r12, 6.2831854820251465, r28)
			r28 = (r13 * r10)
			r13 = fma(r15, D[5][2], r33)
			r33 = fma(r1, D[4][3], r16)
			r16 = fma(r17, r36, r31)
			r17 = fma(r15, D[6][2], r14)
			r14 = fma(r19, r36, r4)
			r19 = fma(r30, r36, r35)
			r30 = fma(r1, D[5][3], r13)
			r13 = (0.0 + r33)
			r33 = fma(r1, D[6][3], r17)
			r17 = cos(r16)
			r1 = (0.0 + r30)
			r30 = sin(r14)
			r35 = (r13 * r13)
			r36 = fma(r22, r21, r11)
			r11 = (0.0 + r33)
			r33 = fma(r20, r21, r3)
			r3 = (r26 * r34)
			r34 = cos(r14)
			r14 = fma(r1, r1, r35)
			r35 = sin(r19)
			r26 = (r36 * D[6][1])
			r4 = cos(r19)
			r19 = (r36 * D[5][1])
			r15 = sin(r16)
			r16 = (r36 * D[4][1])
			r36 = (r18 * r27)
			r27 = fma(r32, r21, r24)
			r24 = fma(r11, r11, r14)
			r14 = fma(r33, D[6][2], r26)
			r26 = sqrt(r24)
			r24 = fma(r33, D[5][2], r19)
			r19 = fma(r33, D[4][2], r16)
			r33 = (r34 * r17)
			r16 = (r34 * r35)
			r21 = (r34 * r4)
			r34 = (r30 * r4)
			r18 = (r4 * r17)
			r4 = (r35 * r30)
			r31 = (r35 * r17)
			r35 = (r30 * r17)
			r17 = fma(r27, D[6][3], r14)
			r14 = fma(r27, D[4][3], r19)
			r19 = (r26 < 0.0010000000474974513)
			r26 = fma(r27, D[5][3], r24)
			r24 = (0.0 - r34)
			r27 = fma(r15, r16, r24)
			r24 = (0.0 - r16)
			r16 = fma(r15, r34, r24)
			r34 = fma(r15, r21, r4)
			r24 = fma(r15, r4, r21)
			r21 = r13
			r13 = r11
			r11 = r1
			if r19 then
				r19 = (r22 * D[6][1])
				r1 = (r22 * D[5][1])
				r4 = (r22 * D[4][1])
				r22 = fma(r20, D[6][2], r19)
				r19 = fma(r20, D[5][2], r1)
				r1 = fma(r20, D[4][2], r4)
				r4 = fma(r32, D[6][3], r22)
				r22 = fma(r32, D[5][3], r19)
				r19 = fma(r32, D[4][3], r1)
				r32 = (0.0 + r4)
				r4 = (0.0 + r22)
				r22 = (0.0 + r19)
				r21 = r22
				r13 = r32
				r11 = r4
			end
			K[28] = (r28 * D[3][2])
			K[24] = (r3 * D[3][3])
			K[29] = (r36 * D[3][4])
			K[15] = (r17 + D[6][4])
			K[31] = (r26 + D[5][4])
			K[25] = (r14 + D[4][4])
			r14 = (0.0 - K[25])
			r26 = (r14 + W[17][1])
			r14 = (0.0 - K[31])
			r17 = (r14 + W[17][2])
			r14 = (0.0 - K[15])
			r36 = (r14 + W[17][3])
			r14 = (r26 * r26)
			r3 = fma(r17, r17, r14)
			r14 = fma(r36, r36, r3)
			r3 = rsq(r14)
			r14 = (r26 * r3)
			r26 = (r17 * r3)
			r17 = (r36 * r3)
			K[12] = (r14 * 0)
			K[22] = (r26 * 0)
			K[13] = (r17 * 0)
			r17 = (r21 * r21)
			r26 = (r13 * r6)
			r14 = (r11 * r5)
			r3 = fma(r11, r11, r17)
			r17 = (r26 == r14)
			r26 = fma(r13, r13, r3)
			r3 = rsq(r26)
			r26 = r5
			r14 = r8
			r36 = r6
			if r17 then
				r28 = fma(r2, 0.0010000000474974513, r5)
				r26 = r28
			end
			if r17 then
				r28 = fma(r7, 0.0010000000474974513, r8)
				r14 = r28
			end
			if r17 then
				r17 = fma(r9, 0.0010000000474974513, r6)
				r36 = r17
			end
			r17 = (r3 * r11)
			r11 = (r3 * r13)
			r13 = (r3 * r21)
			r21 = (0.0 - r26)
			r3 = (r17 * r21)
			r21 = (0.0 - r14)
			r6 = (r11 * r21)
			r21 = (r16 * r17)
			r9 = (r16 * r11)
			r28 = (0.0 - r36)
			r7 = (0.0 - r3)
			r3 = fma(r11, r28, r7)
			r7 = (0.0 - r26)
			r26 = (0.0 - r6)
			r6 = fma(r13, r7, r26)
			r7 = (0.0 - r36)
			r36 = (r13 * r7)
			r7 = (r3 * r3)
			r26 = (0.0 - r14)
			r14 = (0.0 - r36)
			r36 = fma(r17, r26, r14)
			K[16] = (K[31] + K[22])
			r26 = (r16 * r13)
			r16 = fma(r6, r6, r7)
			K[17] = (K[25] + K[12])
			r7 = (0.0 - W[17][2])
			r14 = (K[16] + r7)
			r7 = (r18 * r13)
			r28 = fma(r36, r36, r16)
			r16 = (0.0 - W[17][1])
			r8 = (K[17] + r16)
			r16 = rsq(r28)
			r28 = (r8 * r8)
			K[23] = (K[15] + K[13])
			r8 = fma(r14, r14, r28)
			r28 = (r3 * r16)
			r3 = (r6 * r16)
			r6 = (r36 * r16)
			r36 = (0.0 - W[17][3])
			r16 = (K[23] + r36)
			r36 = (r18 * r17)
			r14 = (r18 * r11)
			r18 = (0.0 - r28)
			r2 = fma(r15, r18, r7)
			r7 = (r17 * r6)
			r18 = (r34 * r17)
			r5 = fma(r16, r16, r8)
			r8 = (0.0 - r3)
			r16 = fma(r15, r8, r36)
			r36 = sqrt(r5)
			r5 = (0.0 - r6)
			r8 = fma(r15, r5, r14)
			r15 = (0.0 - r7)
			r7 = fma(r11, r3, r15)
			r15 = (r11 * r28)
			r14 = (r34 * r13)
			r5 = fma(r33, r3, r18)
			r18 = (r34 * r11)
			r11 = (r13 * r3)
			K[14] = fma(r31, r7, r2)
			r2 = (0.0 - r15)
			r15 = fma(r13, r6, r2)
			r13 = fma(r33, r28, r14)
			r14 = fma(r35, r3, r21)
			r21 = fma(r33, r6, r18)
			r33 = (0.0 - r11)
			r11 = fma(r17, r28, r33)
			r17 = fma(r35, r28, r26)
			r26 = fma(r35, r6, r9)
			K[11] = fma(r31, r15, r16)
			K[10] = fma(r27, r7, r13)
			K[26] = fma(r31, r11, r8)
			K[9] = fma(r27, r15, r5)
			K[8] = fma(r24, r7, r17)
			K[7] = fma(r27, r11, r21)
			K[30] = fma(r24, r15, r14)
			K[27] = fma(r24, r11, r26)
			r11 = mn(r36, 1)
			K[19] = (r11 * 1)
			K[20] = (0.0 - K[17])
			K[18] = (0.0 - K[16])
			K[21] = (0.0 - K[23])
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
			r5 = (K[29] * r7)
			r7 = (K[28] * r8)
			r8 = fma(0.5, 0, r6)
			r6 = (K[24] * r8)
			r8 = (r6 * K[14])
			r9 = (r6 * K[11])
			r10 = fma(r7, K[10], r8)
			r8 = (r6 * K[26])
			r6 = fma(r7, K[9], r9)
			r9 = fma(r5, K[8], r10)
			r10 = fma(r7, K[7], r8)
			r8 = fma(r5, K[30], r6)
			r6 = (K[25] + r9)
			r9 = fma(r5, K[27], r10)
			r10 = (K[31] + r8)
			r8 = (r6 + K[12])
			r6 = (K[15] + r9)
			r9 = (r10 + K[22])
			r10 = (r8 + K[20])
			r8 = (r6 + K[13])
			r6 = (r9 + K[18])
			r9 = (0.0 + r10)
			r10 = (r8 + K[21])
			r8 = (0.0 + r6)
			r6 = fma(K[19], r9, K[17])
			r9 = fma(K[19], r8, K[16])
			r8 = (0.0 + r10)
			r10 = (r6 * W[11][1])
			r5 = (r6 * W[9][1])
			r7 = (r6 * W[8][1])
			r11 = (r6 * W[10][1])
			r6 = fma(K[19], r8, K[23])
			r8 = fma(r9, W[11][2], r10)
			r10 = fma(r9, W[9][2], r5)
			r5 = fma(r9, W[8][2], r7)
			r7 = fma(r9, W[10][2], r11)
			r9 = fma(r6, W[11][3], r8)
			r8 = fma(r6, W[9][3], r10)
			r10 = fma(r6, W[8][3], r5)
			r5 = fma(r6, W[10][3], r7)
			r6 = (r9 + W[11][4])
			r9 = (r8 + W[9][4])
			r8 = (r10 + W[8][4])
			r10 = (r5 + W[10][4])
			r4 = r8
			r2 = r9
			r1 = r10
			r3 = r6
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

