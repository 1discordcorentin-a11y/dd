-- oink.industries
-- lua source: lua/zarev/vp/za0059/ew0059_sign__smoke.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37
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
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.LocalDiffAttr[1]
			r2 = A.LocalDiffAttr[2]
			r7 = A.LocalDiffAttr[3]
			r8 = (r5 * D[6][1])
			r9 = (r5 * D[5][1])
			r10 = (r5 * D[4][1])
			r5 = fma(r2, D[6][2], r8)
			r8 = fma(r2, D[5][2], r9)
			r9 = fma(r2, D[4][2], r10)
			r2 = fma(r7, D[6][3], r5)
			r5 = A.RandomAttr[2]
			r10 = (r4 * 2.0)
			r11 = floor(r10)
			r10 = fma(r7, D[5][3], r8)
			r8 = (r11 < 0.0)
			r12 = (r8 and 1.0 or 0.0)
			r8 = (r11 > 0.0)
			r11 = (r8 and 1.0 or 0.0)
			r8 = A.RandomAttr[3]
			r13 = (r5 * 2.0)
			r14 = (0.0 - r12)
			r12 = (r14 + r11)
			r11 = floor(r13)
			r13 = fma(r7, D[4][3], r9)
			r7 = (r3 + 0)
			r9 = (r3 + (-0.18000000715255737))
			r14 = (r3 + (-0.11999999731779099))
			r15 = (r3 + (-0.68000000715255737))
			r16 = fma(14.333333892126891, r7, 0)
			r17 = fma(14.333333892126891, r7, 0)
			r18 = fma(14.333333892126891, r7, 0)
			r7 = fma((-0.22000002861022949), r9, 1.3700000047683716)
			r19 = fma((-0.22000002861022949), r9, 1.3700000047683716)
			r20 = fma((-0.22000002861022949), r9, 1.3700000047683716)
			r9 = (r3 + (-0.87000000476837158))
			r21 = fma((-5.8333327745398798), r14, 1.7200000286102295)
			r22 = (r11 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma((-5.8333327745398798), r14, 1.7200000286102295)
			r24 = (r11 > 0.0)
			r11 = (r24 and 1.0 or 0.0)
			r24 = fma((-5.8333327745398798), r14, 1.7200000286102295)
			r14 = (r8 * 2.0)
			r25 = fma((-1.4210525490240367), r15, 1.2599999904632568)
			r26 = floor(r14)
			r14 = fma((-7.6153849680748342), r9, 0.99000000953674316)
			r27 = (0.0 - r23)
			r23 = (r27 + r11)
			r11 = fma((-7.6153849680748342), r9, 0.99000000953674316)
			r27 = (r3 >= 0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = fma((-1.4210525490240367), r15, 1.2599999904632568)
			r29 = (r3 >= 0.11999999731779099)
			r30 = (r29 and 1.0 or 0.0)
			r29 = fma((-1.4210525490240367), r15, 1.2599999904632568)
			r15 = fma((-7.6153849680748342), r9, 0.99000000953674316)
			r9 = fma(r28, 0, 0)
			r31 = fma(r28, 0, 0)
			r32 = fma(r28, 0, 0)
			r33 = (0.0 - r28)
			r34 = fma(r30, r33, r28)
			r33 = (r26 < 0.0)
			r28 = (r33 and 1.0 or 0.0)
			r33 = (r4 + r5)
			r35 = (r26 > 0.0)
			r26 = (r35 and 1.0 or 0.0)
			r35 = (r3 >= 0.18000000715255737)
			r36 = (r35 and 1.0 or 0.0)
			r35 = fma(r16, r34, r32)
			r16 = (r5 + r8)
			r32 = (r4 + r8)
			r37 = (0.0 - r28)
			r28 = (r37 + r26)
			r26 = fma(r33, 0.5, (-0.5))
			r33 = (0.0 - r36)
			r37 = fma(r30, r33, r30)
			r30 = fma(r16, 0.5, (-0.5))
			r16 = fma(r32, 0.5, (-0.5))
			r32 = (r3 >= 0.68000000715255737)
			r33 = (r32 and 1.0 or 0.0)
			r32 = fma(r17, r34, r9)
			r17 = fma(r18, r34, r31)
			r31 = (r30 * 0)
			r30 = A.InitRotateAttr[1]
			r34 = A.InitRotateAttr[2]
			r18 = A.InitRotateAttr[3]
			r9 = (r26 * 0)
			r26 = fma(r21, r37, r35)
			r35 = (0.0 - r33)
			r21 = fma(r36, r35, r36)
			r36 = (r28 * 0)
			r28 = fma(r22, r37, r32)
			r22 = fma(r31, 2.0, 0)
			r31 = fma(r24, r37, r17)
			r24 = (r23 * 0)
			r23 = (r16 * 0)
			r16 = fma(r9, 2.0, 0)
			r9 = (r12 * 0)
			r12 = fma(r7, r21, r26)
			r26 = (r22 * r36)
			r7 = fma(r19, r21, r28)
			r19 = A.ScaleAttr[3]
			r28 = fma(r20, r21, r31)
			K[19] = (0.0 + r13)
			r13 = (r16 * r24)
			r31 = (r3 >= 0.87000000476837158)
			r20 = (r31 and 1.0 or 0.0)
			r31 = fma(r23, 2.0, 0)
			r23 = (r3 >= 1)
			r3 = (r23 and 1.0 or 0.0)
			r23 = (r24 * r30)
			r24 = fma(r26, (-2.0), r22)
			K[23] = (0.0 + r10)
			r10 = (K[19] * K[19])
			r26 = (r36 * r34)
			r36 = (r31 * r9)
			r22 = fma(r23, (-2.0), r30)
			r30 = (0.0 + r2)
			r2 = (0.0 - r20)
			r23 = fma(r33, r2, r33)
			r33 = fma(K[23], K[23], r10)
			r10 = (0.0 - r3)
			r2 = fma(r20, r10, r20)
			K[30] = (r30 + 9.99999997E-07)
			r30 = fma(r27, r23, r12)
			r27 = (r9 * r18)
			r9 = fma(r26, (-2.0), r34)
			r34 = (r4 + (-0.5))
			r4 = fma(r29, r23, r7)
			r29 = A.ScaleAttr[2]
			K[21] = fma(K[30], K[30], r33)
			r33 = fma(r15, r2, r30)
			r30 = rsq(K[21])
			r15 = fma(r25, r23, r28)
			r25 = fma(r27, (-2.0), r18)
			r27 = fma(r13, (-2.0), r16)
			r13 = (r5 + (-0.5))
			r5 = fma(r34, 0, r22)
			r34 = (r8 + (-0.5))
			r8 = fma(r3, 0, r33)
			r33 = fma(r14, r2, r4)
			r14 = fma(r11, r2, r15)
			r15 = fma(r13, 6.2831854820251465, r9)
			K[24] = (K[23] * r30)
			r9 = fma(r27, r1, r5)
			r27 = fma(r36, (-2.0), r31)
			r36 = fma(r34, 0, r25)
			r25 = (r6 * r8)
			r8 = fma(r3, 0, r33)
			r33 = fma(r3, 0, r14)
			K[16] = (K[30] * r30)
			r14 = (0.0 - W[16][3])
			r3 = (K[24] * r14)
			r14 = fma(r27, r1, r36)
			r27 = fma(r24, r1, r15)
			K[25] = (K[19] * r30)
			r30 = (r8 * r29)
			r8 = (0.0 - W[16][1])
			r29 = (K[16] * r8)
			r8 = (0.0 - W[16][2])
			r1 = (0.0 - r3)
			r3 = fma(K[16], r8, r1)
			r8 = (r33 * r19)
			r19 = sin(r14)
			r33 = cos(r14)
			r14 = (0.0 - W[16][3])
			r1 = (0.0 - r29)
			r29 = fma(K[25], r14, r1)
			r1 = sin(r27)
			r14 = cos(r27)
			r27 = (0.0 - W[16][2])
			r24 = (K[25] * r27)
			r27 = cos(r9)
			r15 = (r3 * r3)
			r36 = sin(r9)
			K[26] = (r25 * D[3][2])
			K[32] = (r8 * D[3][4])
			r8 = (0.0 - W[16][1])
			r25 = (0.0 - r24)
			r24 = fma(K[24], r8, r25)
			r25 = fma(r29, r29, r15)
			K[20] = (r30 * D[3][3])
			r30 = (r33 * r1)
			r15 = (r33 * r14)
			r8 = fma(r24, r24, r25)
			r25 = (r14 * r27)
			r9 = (r14 * r36)
			r14 = rsq(r8)
			r8 = (r1 * r36)
			r6 = (r33 * r36)
			r36 = (r33 * r27)
			r33 = (r27 * r1)
			r1 = fma(r19, r25, r8)
			r27 = fma(r19, r8, r25)
			r8 = (K[16] * r36)
			r25 = (0.0 - r33)
			r34 = fma(r19, r9, r25)
			r25 = (0.0 - r9)
			r9 = fma(r19, r33, r25)
			r25 = (r24 * r14)
			r24 = (r29 * r14)
			r29 = (K[24] * r1)
			r33 = (r3 * r14)
			r14 = (K[25] * r36)
			r3 = (K[16] * r1)
			r31 = (K[25] * r1)
			r1 = (K[24] * r36)
			r36 = fma(r24, r15, r29)
			r29 = (K[24] * r25)
			r5 = (0.0 - r19)
			r13 = fma(r33, r5, r14)
			r5 = fma(r25, r15, r3)
			r3 = (K[16] * r33)
			r14 = fma(r33, r15, r31)
			r31 = (0.0 - r19)
			r15 = fma(r24, r31, r1)
			r1 = (0.0 - r29)
			r29 = fma(K[16], r24, r1)
			r1 = (0.0 - r19)
			r19 = fma(r25, r1, r8)
			r1 = (K[25] * r24)
			r8 = (K[25] * r9)
			r31 = (0.0 - r3)
			r3 = fma(K[25], r25, r31)
			r31 = (K[16] * r9)
			K[9] = fma(r29, r6, r13)
			r13 = (K[24] * r9)
			r9 = (0.0 - r1)
			r1 = fma(K[24], r33, r9)
			r9 = fma(r33, r30, r8)
			K[17] = fma(r29, r34, r14)
			K[18] = fma(r3, r6, r15)
			r15 = fma(r25, r30, r31)
			K[13] = fma(r1, r6, r19)
			K[14] = fma(r29, r27, r9)
			K[29] = fma(r3, r34, r36)
			r36 = fma(r24, r30, r13)
			r30 = A.LocalPosAttr[1]
			r24 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			K[22] = fma(r1, r34, r5)
			K[27] = fma(r1, r27, r15)
			K[28] = fma(r3, r27, r36)
			r36 = (r30 * D[6][1])
			r3 = (r30 * D[4][1])
			r27 = (r30 * D[5][1])
			r30 = fma(r24, D[6][2], r36)
			r36 = fma(r24, D[4][2], r3)
			r3 = fma(r24, D[5][2], r27)
			r24 = fma(r13, D[6][3], r30)
			r30 = fma(r13, D[4][3], r36)
			r36 = fma(r13, D[5][3], r3)
			K[8] = (r24 + D[6][4])
			K[7] = (r30 + D[4][4])
			K[31] = (r36 + D[5][4])
			r36 = (0.0 - W[17][1])
			r30 = (K[7] + r36)
			r36 = (0.0 - W[17][2])
			r24 = (K[31] + r36)
			r36 = (r30 * r30)
			r30 = fma(r24, r24, r36)
			r36 = (0.0 - W[17][3])
			r24 = (K[8] + r36)
			r36 = fma(r24, r24, r30)
			r30 = sqrt(r36)
			r36 = mn(r30, 2)
			K[10] = (r36 * 0.5)
			K[15] = (0.0 - K[7])
			K[12] = (0.0 - K[31])
			K[11] = (0.0 - K[8])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21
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
			r5 = K[19]
			r6 = K[23]
			r7 = K[30]
			r8 = px
			r9 = py
			r10 = pz
			r11 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r9)
			r9 = (K[32] * r10)
			r10 = (K[20] * r8)
			r8 = (K[26] * r11)
			r11 = (r10 * K[9])
			r12 = (r10 * K[18])
			r13 = fma(K[17], r8, r11)
			r11 = (r10 * K[13])
			r10 = fma(K[29], r8, r12)
			r12 = fma(K[14], r9, r13)
			r13 = fma(K[22], r8, r11)
			r11 = fma(K[28], r9, r10)
			r10 = (0.0 + r12)
			r12 = fma(K[27], r9, r13)
			r13 = (0.0 + r11)
			r11 = (r10 * r10)
			r9 = (0.0 + r12)
			r12 = fma(r13, r13, r11)
			r11 = fma(r9, r9, r12)
			r12 = sqrt(r11)
			r8 = (r12 > 0.0)
			r12 = (K[7] + r10)
			r14 = (K[31] + r13)
			r15 = (K[8] + r9)
			r16 = r12
			r17 = r14
			r18 = r15
			if r8 then
				r8 = (0.0 < D[2][4])
				r19 = sqrt(K[21])
				r20 = rsq(r11)
				r11 = (r19 > 0.0)
				r19 = (r10 * r20)
				r10 = (r13 * r20)
				r13 = (r9 * r20)
				if (not r8) then
					r8 = A.LocalVecAttr[1]
					r9 = A.LocalVecAttr[2]
					r20 = A.LocalVecAttr[3]
					r21 = (r8 * r8)
					r8 = fma(r9, r9, r21)
					r9 = fma(r20, r20, r8)
					r8 = sqrt(r9)
					r9 = (K[25] * r8)
					r20 = (K[24] * r8)
					r21 = (K[16] * r8)
					r5 = r9
					r6 = r20
					r7 = r21
				end
				if r11 then
					r11 = (K[25] * r19)
					r19 = (r5 * 0.20000000298023224)
					r5 = (r6 * 0.20000000298023224)
					r6 = (r7 * 0.20000000298023224)
					r7 = fma(K[24], r10, r11)
					r10 = fma(K[16], r13, r7)
					r13 = fma(r10, r19, r12)
					r19 = fma(r10, r5, r14)
					r5 = fma(r10, r6, r15)
					r16 = r13
					r17 = r19
					r18 = r5
				end
			end
			r5 = (K[15] + r16)
			r16 = (K[12] + r17)
			r17 = (K[11] + r18)
			r18 = fma(K[10], r5, K[7])
			r5 = fma(K[10], r16, K[31])
			r16 = fma(K[10], r17, K[8])
			r17 = (r18 * W[8][1])
			r19 = (r18 * W[10][1])
			r13 = (r18 * W[11][1])
			r6 = (r18 * W[9][1])
			r18 = fma(r5, W[8][2], r17)
			r17 = fma(r5, W[10][2], r19)
			r19 = fma(r5, W[11][2], r13)
			r13 = fma(r5, W[9][2], r6)
			r6 = fma(r16, W[8][3], r18)
			r18 = fma(r16, W[10][3], r17)
			r17 = fma(r16, W[11][3], r19)
			r19 = fma(r16, W[9][3], r13)
			r13 = (r6 + W[8][4])
			r6 = (r18 + W[10][4])
			r18 = (r17 + W[11][4])
			r17 = (r19 + W[9][4])
			r4 = r13
			r2 = r17
			r1 = r6
			r3 = r18
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

